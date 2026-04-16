import ModelIO

struct ExportManager {
    // Model-viewer JS for offline viewing
    private static let modelViewerJS = """
    // Placeholder for model-viewer.min.js content
    // In production, replace with the full minified JS from https://unpkg.com/@google/model-viewer/dist/model-viewer.min.js
    console.log('Model-viewer JS loaded');
    """
    static func exportToSTL(usdzURL: URL, completion: @escaping (URL?) -> Void) {
        let asset = MDLAsset(url: usdzURL)
        let stlURL = FileManager.default.temporaryDirectory.appendingPathComponent("model.stl")
        do {
            try asset.export(to: stlURL)
            completion(stlURL)
        } catch {
            print("Export failed: \(error)")
            completion(nil)
        }
    }

    static func exportToOBJ(usdzURL: URL, completion: @escaping (URL?) -> Void) {
        let asset = MDLAsset(url: usdzURL)
        let objURL = FileManager.default.temporaryDirectory.appendingPathComponent("model.obj")
        do {
            try asset.export(to: objURL)
            completion(objURL)
        } catch {
            print("Export failed: \(error)")
            completion(nil)
        }
    }

    static func exportToGLB(usdzURL: URL, completion: @escaping (URL?) -> Void) {
        let asset = MDLAsset(url: usdzURL)
        let glbURL = FileManager.default.temporaryDirectory.appendingPathComponent("model.glb")
        do {
            try asset.export(to: glbURL)
            completion(glbURL)
        } catch {
            print("Export failed: \(error)")
            completion(nil)
        }
    }

    static func createWebViewerHTML(usdzURL: URL, scanName: String, completion: @escaping (URL?) -> Void) {
        exportToGLB(usdzURL: usdzURL) { glbURL in
            guard let glbURL = glbURL, let glbData = try? Data(contentsOf: glbURL) else {
                completion(nil)
                return
            }
            let base64GLB = glbData.base64EncodedString()
            let htmlContent = """
            <!DOCTYPE html>
            <html lang="en">
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>\(scanName) - 3D Viewer</title>
                <script type="module">
                \(modelViewerJS)
                </script>
                <style>
                    body { margin: 0; background: #f0f0f0; font-family: Arial, sans-serif; }
                    model-viewer { width: 100%; height: 100vh; }
                </style>
            </head>
            <body>
                <model-viewer src="data:model/gltf-binary;base64,\(base64GLB)" ar ar-modes="webxr scene-viewer quick-look" camera-controls shadow-intensity="1" exposure="1" environment-image="neutral"></model-viewer>
            </body>
            </html>
            """
            let htmlURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(scanName).html")
            do {
                try htmlContent.write(to: htmlURL, atomically: true, encoding: .utf8)
                completion(htmlURL)
            } catch {
                completion(nil)
            }
        }
    }
}