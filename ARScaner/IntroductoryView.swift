import SwiftUI

struct IntroductoryView: View {
    let scan: ScanModel
    @State private var currentPage = 0
    @State private var showARPreview = false

    private let pages = [
        ("Model Info", "cube.fill", "Get to know your scan"),
        ("AR Interactions", "hand.draw.fill", "Learn how to interact"),
        ("Ready to Explore", "eye.fill", "Dive into AR")
    ]

    var body: some View {
        NavigationStack {
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    VStack(spacing: 24) {
                        Spacer()
                        Image(systemName: pages[index].1)
                            .font(.system(size: 80))
                            .foregroundStyle(.blue)
                        Text(pages[index].0)
                            .font(.title.bold())
                        if index == 0 {
                            VStack(spacing: 12) {
                                Text(scan.name).font(.headline)
                                Text(scan.formattedDate).font(.subheadline).foregroundStyle(.secondary)
                                HStack {
                                    Text("Size: \(scan.formattedSize)")
                                    Text("Passes: \(scan.passCount)")
                                }.font(.caption).foregroundStyle(.secondary)
                            }
                        } else if index == 1 {
                            VStack(spacing: 16) {
                                HStack(spacing: 20) {
                                    VStack {
                                        Image(systemName: "hand.pinch.fill").font(.title)
                                        Text("Pinch").font(.caption)
                                    }
                                    VStack {
                                        Image(systemName: "hand.draw.fill").font(.title)
                                        Text("Rotate").font(.caption)
                                    }
                                    VStack {
                                        Image(systemName: "hand.point.up.fill").font(.title)
                                        Text("Move").font(.caption)
                                    }
                                }
                                Text("Pinch to scale • Two fingers to rotate • Drag to move").font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.secondary)
                            }
                        } else {
                            Text("Tap below to start exploring your model in AR").font(.subheadline).foregroundStyle(.secondary)
                            Button("Start AR View") {
                                showARPreview = true
                            }.buttonStyle(PrimaryButtonStyle(color: .blue)).padding(.top, 20)
                        }
                        Spacer()
                        HStack(spacing: 8) {
                            ForEach(0..<pages.count, id: \.self) { i in
                                Circle().fill(i == currentPage ? Color.blue : Color.gray.opacity(0.5)).frame(width: 8, height: 8)
                            }
                        }.padding(.bottom, 40)
                    }.padding(.horizontal, 40).tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .navigationTitle("AR Preview Intro")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(.systemBackground).ignoresSafeArea())
            .fullScreenCover(isPresented: $showARPreview) { ARPreviewView(scan: scan).ignoresSafeArea() }
        }
    }
}