import SwiftUI
import QuickLook
import RealityKit
import UIKit
import ARKit
import Accelerate

enum Unit: String, CaseIterable {
    case meters = "m"
    case cm = "cm"
    case inches = "in"
}

enum PreviewMode {
    /// Quick Look preview mode
    case quickLook
    /// Measurements preview mode
    case measurements
    /// Annotations preview mode
    case annotations
}

struct ARPreviewView: View {
    let scan: ScanModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMode: PreviewMode = .quickLook
    
    var body: some View {
        ZStack {
            if selectedMode == .quickLook {
                ARQuickLookView(scan: scan)
            } else {
                MeasurementsView(scan: scan, mode: selectedMode)
            }
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding(.leading, 16)
                    .padding(.top, 16)
                    Spacer()
                }
                Picker("", selection: $selectedMode) {
                    Text("AR View").tag(PreviewMode.quickLook)
                    Text("Measurements").tag(PreviewMode.measurements)
                    Text("Annotations").tag(PreviewMode.annotations)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                Spacer()
            }
        }
        .edgesIgnoringSafeArea(.all)
    }
}

struct MeasurementsView: UIViewControllerRepresentable {
    let scan: ScanModel
    let mode: PreviewMode

    func makeUIViewController(context: Context) -> ARViewController {
        return ARViewController(scan: scan, mode: mode)
    }

    func updateUIViewController(_ uiViewController: ARViewController, context: Context) {}
}

class ARViewController: UIViewController {
    var scan: ScanModel
    let mode: PreviewMode
    var unit: Unit = .meters
    var markers: [SIMD3<Float>] = []
    var distanceLabel: UILabel!
    var unitButton: UIButton!
    var markerAnchors: [AnchorEntity] = []
    var lineAnchor: AnchorEntity?
    var annotationAnchors: [AnchorEntity] = []
    var annotations: [Annotation] = []
    var url: URL!
    let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
    var selectedAnnotationIndex: Int?
    var hintsView: UIView?

    var modelAnchor: AnchorEntity!
    var initialScale: SIMD3<Float> = .one
    var initialOrientation: simd_quatf = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
    var initialPosition: SIMD3<Float> = .zero
    var panOffset: SIMD3<Float>?
    var lightingAnchor: AnchorEntity?
    var lightingView: UIView?

    init(scan: ScanModel, mode: PreviewMode) {
        self.scan = scan
        self.mode = mode
        self.url = scan.folderURL.appendingPathComponent("annotations.json")
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        feedbackGenerator.prepare()

        let arView = ARView(frame: view.bounds)
        arView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(arView)

        // Add hints view if not dismissed
        if !UserDefaults.standard.bool(forKey: "hintsDismissed") {
            addHintsView()
        }

        distanceLabel = UILabel(frame: CGRect(x: 20, y: 50, width: 200, height: 50))
        distanceLabel.textColor = .white
        distanceLabel.backgroundColor = .black.withAlphaComponent(0.5)
        view.addSubview(distanceLabel)

        let instructionLabel = UILabel()
        if mode == .measurements {
            instructionLabel.text = "Tap to place markers"
        } else {
            instructionLabel.text = "Tap to add annotations"
        }
        instructionLabel.textColor = .white
        instructionLabel.backgroundColor = .black.withAlphaComponent(0.5)
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 0
        instructionLabel.frame = CGRect(x: 20, y: view.bounds.height - 100, width: view.bounds.width - 40, height: 60)
        view.addSubview(instructionLabel)

        let resetButton = UIButton(type: .system)
        resetButton.setTitle("Reset", for: .normal)
        resetButton.setTitleColor(.white, for: .normal)
        resetButton.backgroundColor = .black.withAlphaComponent(0.5)
        resetButton.layer.cornerRadius = 5
        resetButton.frame = CGRect(x: view.bounds.width - 80, y: 50, width: 60, height: 40)
        resetButton.addTarget(self, action: #selector(resetMarkers), for: .touchUpInside)
        view.addSubview(resetButton)

        let lightingButton = UIButton(type: .system)
        lightingButton.setTitle("Light", for: .normal)
        lightingButton.setTitleColor(.white, for: .normal)
        lightingButton.backgroundColor = .black.withAlphaComponent(0.5)
        lightingButton.layer.cornerRadius = 5
        lightingButton.frame = CGRect(x: view.bounds.width - 150, y: 50, width: 60, height: 40)
        lightingButton.addTarget(self, action: #selector(toggleLightingControls), for: .touchUpInside)
        view.addSubview(lightingButton)

        unitButton = UIButton(type: .system)
        unitButton.setTitle("Unit: \(unit.rawValue)", for: .normal)
        unitButton.setTitleColor(.white, for: .normal)
        unitButton.backgroundColor = .black.withAlphaComponent(0.5)
        unitButton.layer.cornerRadius = 5
        unitButton.frame = CGRect(x: view.bounds.width - 160, y: 50, width: 80, height: 40)
        unitButton.addTarget(self, action: #selector(cycleUnit), for: .touchUpInside)
        view.addSubview(unitButton)

        // Configure AR session
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        arView.session.run(config)

        // Load model
        let anchor = AnchorEntity()
        do {
            let model = try Entity.load(contentsOf: scan.modelURL)
            anchor.addChild(model)
            model.components.set(CollisionComponent(shapes: [.generateBox(size: model.visualBounds(relativeTo: nil).extents)]))
            arView.scene.addAnchor(anchor)

            modelAnchor = anchor
            initialScale = anchor.scale
            initialOrientation = anchor.orientation
            initialPosition = anchor.position

            // Add default lighting
            addDefaultLighting(to: arView)
        } catch {
            print("Failed to load model: \(error)")
        }

        // Load existing annotations
        if let data = try? Data(contentsOf: url), let loaded = try? JSONDecoder().decode([Annotation].self, from: data) {
            annotations = loaded
        }
        for annotation in annotations {
            placeAnnotation(at: annotation.position, text: annotation.text, in: arView)
        }

        // Add tap gesture for placing markers
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        arView.addGestureRecognizer(tapGesture)
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        arView.addGestureRecognizer(longPressGesture)

        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        let rotationGesture = UIRotationGestureRecognizer(target: self, action: #selector(handleRotation(_:)))
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        arView.addGestureRecognizer(pinchGesture)
        arView.addGestureRecognizer(rotationGesture)
        arView.addGestureRecognizer(panGesture)
    }

    func addHintsView() {
        let hintsView = UIView(frame: CGRect(x: 0, y: view.bounds.height - 100, width: view.bounds.width, height: 80))
        hintsView.backgroundColor = .black.withAlphaComponent(0.5)

        let label = UILabel(frame: CGRect(x: 20, y: 10, width: view.bounds.width - 80, height: 60))
        label.text = "Pinch to scale • Rotate with two fingers • Drag to move"
        label.textColor = .white
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 2
        label.textAlignment = .center
        hintsView.addSubview(label)

        let closeButton = UIButton(type: .system)
        closeButton.setTitle("×", for: .normal)
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.frame = CGRect(x: view.bounds.width - 60, y: 20, width: 40, height: 40)
        closeButton.addTarget(self, action: #selector(dismissHints), for: .touchUpInside)
        hintsView.addSubview(closeButton)

        view.addSubview(hintsView)
        self.hintsView = hintsView
    }

    @objc func dismissHints() {
        UserDefaults.standard.set(true, forKey: "hintsDismissed")
        hintsView?.removeFromSuperview()
        hintsView = nil
    }

    @objc func handleTap(_ sender: UITapGestureRecognizer) {
        guard let arView = sender.view as? ARView else { return }
        let location = sender.location(in: arView)

        if let result = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .any).first {
            let position = SIMD3<Float>(result.worldTransform.columns.3.x, result.worldTransform.columns.3.y, result.worldTransform.columns.3.z)

            if mode == .measurements {
                guard markers.count < 2 else { return }
                markers.append(position)

                // Place marker
                let marker = ModelEntity(mesh: .generateSphere(radius: 0.01), materials: [SimpleMaterial(color: .red, isMetallic: false)])
                marker.scale = SIMD3(repeating: 0.1)
                let anchor = AnchorEntity(world: result.worldTransform)
                anchor.addChild(marker)
                arView.scene.addAnchor(anchor)
                 markerAnchors.append(anchor)
                 Entity.animate(.easeInOut(duration: 0.3)) {
                     marker.scale = SIMD3(repeating: 1.0)
                 }
                 feedbackGenerator.impactOccurred()

                if markers.count == 2 {
                    drawLine(from: markers[0], to: markers[1])
                    let distance = simd_distance(markers[0], markers[1])
                    let multiplier: Float
                    switch unit {
                    case .meters: multiplier = 1
                    case .cm: multiplier = 100
                    case .inches: multiplier = 39.37
                    }
                    distanceLabel.text = String(format: "%.2f %@", distance * multiplier, unit.rawValue)
                }
            } else if mode == .annotations {
                guard annotations.count < 10 else { return }
                // place pin
                let pin = ModelEntity(mesh: .generateCylinder(height: 0.05, radius: 0.005), materials: [SimpleMaterial(color: .yellow, isMetallic: false)])
                pin.scale = SIMD3(repeating: 0.1)
                let anchor = AnchorEntity(world: result.worldTransform)
                anchor.addChild(pin)
                arView.scene.addAnchor(anchor)
                 annotationAnchors.append(anchor)
                 Entity.animate(.easeInOut(duration: 0.3)) {
                     pin.scale = SIMD3(repeating: 1.0)
                 }

                // show UIAlertController
                let alert = UIAlertController(title: "Add Note", message: nil, preferredStyle: .alert)
                alert.addTextField { textField in
                    textField.placeholder = "Enter note"
                }
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
                    // remove the pin if cancelled
                    arView.scene.removeAnchor(anchor)
                    self.annotationAnchors.removeLast()
                }))
                alert.addAction(UIAlertAction(title: "Add", style: .default, handler: { [self] _ in
                    if let text = alert.textFields?.first?.text, !text.isEmpty {
                        // add text entity
                        let textMesh = MeshResource.generateText(text, extrusionDepth: 0.001, font: .systemFont(ofSize: 0.01))
                        let textEntity = ModelEntity(mesh: textMesh, materials: [SimpleMaterial(color: .black, isMetallic: false)])
                        textEntity.position = SIMD3<Float>(0, 0.06, 0)
                        anchor.addChild(textEntity)

                        // add Annotation and save
                        let annotation = Annotation(id: UUID().uuidString, position: position, text: text)
                        annotations.append(annotation)
                        saveAnnotations()
                        feedbackGenerator.impactOccurred()
                    } else {
                        // remove if no text
                        arView.scene.removeAnchor(anchor)
                        self.annotationAnchors.removeLast()
                    }
                }))
                present(alert, animated: true)
            }
        }
    }

    @objc func handleLongPress(_ sender: UILongPressGestureRecognizer) {
        guard let arView = sender.view as? ARView else { return }
        if mode != .annotations { return }
        let location = sender.location(in: arView)
        if let result = arView.hitTest(location, query: .all, mask: .all).first {
            // find annotation index
            for i in 0..<annotationAnchors.count {
                if annotationAnchors[i].children.contains(where: { $0 == result.entity || $0.children.contains(result.entity) }) {
                    selectedAnnotationIndex = i
                    showAnnotationMenu(at: location)
                    break
                }
            }
        }
    }

    func drawLine(from: SIMD3<Float>, to: SIMD3<Float>) {
        guard let arView = self.view as? ARView else { return }
        let midpoint = (from + to) / 2
        let direction = to - from
        let length = simd_length(direction)
        let box = MeshResource.generateBox(size: [0.005, 0.005, length])
        let material = SimpleMaterial(color: .blue, isMetallic: false)
        let lineEntity = ModelEntity(mesh: box, materials: [material])
        let anchor = AnchorEntity(world: midpoint)
        let axis = normalize(cross(SIMD3<Float>(0,0,1), normalize(direction)))
        let angle = acos(dot(SIMD3<Float>(0,0,1), normalize(direction)))
        let rotation = simd_quaternion(angle, axis)
        anchor.orientation = rotation
        anchor.addChild(lineEntity)
        arView.scene.addAnchor(anchor)
        lineAnchor = anchor
    }

    @objc func resetMarkers() {
        guard let arView = view as? ARView else { return }
        for anchor in markerAnchors {
            arView.scene.removeAnchor(anchor)
        }
        markerAnchors.removeAll()
        if let lineAnchor = lineAnchor {
            arView.scene.removeAnchor(lineAnchor)
            self.lineAnchor = nil
        }
        markers.removeAll()
        if mode == .annotations {
            for anchor in annotationAnchors {
                arView.scene.removeAnchor(anchor)
            }
            annotationAnchors.removeAll()
            annotations.removeAll()
        }
        distanceLabel.text = ""
    }

    @objc func cycleUnit() {
        unit = Unit.allCases[(Unit.allCases.firstIndex(of: unit)! + 1) % Unit.allCases.count]
        unitButton.setTitle("Unit: \(unit.rawValue)", for: .normal)
        if markers.count == 2 {
            let distance = simd_distance(markers[0], markers[1])
            let multiplier: Float
            switch unit {
            case .meters: multiplier = 1
            case .cm: multiplier = 100
            case .inches: multiplier = 39.37
            }
            distanceLabel.text = String(format: "%.2f %@", distance * multiplier, unit.rawValue)
        }
    }

    func placeAnnotation(at position: SIMD3<Float>, text: String, in arView: ARView) {
        let pin = ModelEntity(mesh: .generateCylinder(height: 0.05, radius: 0.005), materials: [SimpleMaterial(color: .yellow, isMetallic: false)])
        let textMesh = MeshResource.generateText(text, extrusionDepth: 0.001, font: .systemFont(ofSize: 0.01))
        let textEntity = ModelEntity(mesh: textMesh, materials: [SimpleMaterial(color: .black, isMetallic: false)])
        textEntity.position = SIMD3<Float>(0, 0.06, 0)
        let anchor = AnchorEntity(world: position)
        anchor.addChild(pin)
        anchor.addChild(textEntity)
        arView.scene.addAnchor(anchor)
        annotationAnchors.append(anchor)
    }

    func saveAnnotations() {
        let data = try? JSONEncoder().encode(annotations)
        try? data?.write(to: url)
    }

    func editAnnotation(at index: Int) {
        let annotation = annotations[index]
        let alert = UIAlertController(title: "Edit Note", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.text = annotation.text
            textField.placeholder = "Enter note"
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default, handler: { [self] _ in
            if let text = alert.textFields?.first?.text, !text.isEmpty {
                annotations[index].text = text
                // Update the text entity
                let anchor = annotationAnchors[index]
                if let textEntity = anchor.children.first(where: { $0 is ModelEntity && ($0 as! ModelEntity).model?.mesh is MeshResource }) as? ModelEntity {
                    let textMesh = MeshResource.generateText(text, extrusionDepth: 0.001, font: .systemFont(ofSize: 0.01))
                    textEntity.model?.mesh = textMesh
                }
                saveAnnotations()
            }
        }))
        present(alert, animated: true)
    }

    func deleteAnnotation(at index: Int) {
        guard let arView = view as? ARView else { return }
        arView.scene.removeAnchor(annotationAnchors[index])
        annotationAnchors.remove(at: index)
        annotations.remove(at: index)
        saveAnnotations()
    }

    func showAnnotationMenu(at location: CGPoint) {
        guard let index = selectedAnnotationIndex else { return }
        let alert = UIAlertController(title: "Annotation", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Edit", style: .default) { _ in self.editAnnotation(at: index) })
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in self.deleteAnnotation(at: index) })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = alert.popoverPresentationController {
            popover.sourceView = self.view
            popover.sourceRect = CGRect(origin: location, size: .zero)
        }
        present(alert, animated: true)
    }

    @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard gesture.state == .changed else { return }
        modelAnchor.scale = initialScale * Float(gesture.scale)
    }

    @objc func handleRotation(_ gesture: UIRotationGestureRecognizer) {
        guard gesture.state == .changed else { return }
        let rotation = initialOrientation * simd_quaternion(Float(gesture.rotation), SIMD3<Float>(0, 1, 0))
        modelAnchor.orientation = rotation
    }

    @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let arView = gesture.view as? ARView else { return }
        let location = gesture.location(in: arView)
        switch gesture.state {
        case .began:
            if let result = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .any).first {
                let translation = SIMD3(result.worldTransform.columns.3.x, result.worldTransform.columns.3.y, result.worldTransform.columns.3.z)
                panOffset = modelAnchor.position - translation
            }
        case .changed:
            if let result = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .any).first, let offset = panOffset {
                let translation = SIMD3(result.worldTransform.columns.3.x, result.worldTransform.columns.3.y, result.worldTransform.columns.3.z)
                modelAnchor.position = translation + offset
            }
        default:
            break
        }
    }

    func addDefaultLighting(to arView: ARView) {
        let lightAnchor = AnchorEntity()
        let directionalLight = DirectionalLight()
        directionalLight.light.intensity = 1000
        directionalLight.light.color = .white
        directionalLight.orientation = simd_quatf(angle: -.pi / 4, axis: [1, 0, 0])
        lightAnchor.addChild(directionalLight)
        arView.scene.addAnchor(lightAnchor)
        lightingAnchor = lightAnchor
    }

    @objc func toggleLightingControls() {
        if lightingView != nil {
            lightingView?.removeFromSuperview()
            lightingView = nil
        } else {
            showLightingControls()
        }
    }

    func showLightingControls() {
        let controlsView = UIView(frame: CGRect(x: 20, y: 100, width: 280, height: 150))
        controlsView.backgroundColor = .black.withAlphaComponent(0.8)
        controlsView.layer.cornerRadius = 10

        let intensityLabel = UILabel(frame: CGRect(x: 10, y: 10, width: 100, height: 20))
        intensityLabel.text = "Intensity"
        intensityLabel.textColor = .white
        controlsView.addSubview(intensityLabel)

        let intensitySlider = UISlider(frame: CGRect(x: 120, y: 10, width: 150, height: 20))
        intensitySlider.minimumValue = 0
        intensitySlider.maximumValue = 2000
        intensitySlider.value = 1000
        intensitySlider.addTarget(self, action: #selector(intensityChanged(_:)), for: .valueChanged)
        controlsView.addSubview(intensitySlider)

        let colorLabel = UILabel(frame: CGRect(x: 10, y: 40, width: 100, height: 20))
        colorLabel.text = "Color"
        colorLabel.textColor = .white
        controlsView.addSubview(colorLabel)

        let colorSlider = UISlider(frame: CGRect(x: 120, y: 40, width: 150, height: 20))
        colorSlider.minimumValue = 0
        colorSlider.maximumValue = 1
        colorSlider.value = 0.5
        colorSlider.addTarget(self, action: #selector(colorChanged(_:)), for: .valueChanged)
        controlsView.addSubview(colorSlider)

        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.frame = CGRect(x: 100, y: 110, width: 80, height: 30)
        closeButton.addTarget(self, action: #selector(closeLightingControls), for: .touchUpInside)
        controlsView.addSubview(closeButton)

        view.addSubview(controlsView)
        lightingView = controlsView
    }

    @objc func intensityChanged(_ slider: UISlider) {
        if let light = lightingAnchor?.children.first as? DirectionalLight {
            light.light.intensity = slider.value
        }
    }

    @objc func colorChanged(_ slider: UISlider) {
        let hue = CGFloat(slider.value)
        let color = UIColor(hue: hue, saturation: 1, brightness: 1, alpha: 1)
        if let light = lightingAnchor?.children.first as? DirectionalLight {
            light.light.color = color
        }
    }
    @objc func closeLightingControls() {
        lightingView?.removeFromSuperview()
        lightingView = nil
    }
}
