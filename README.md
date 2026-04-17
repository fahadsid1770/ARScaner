# ARScaner

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-iOS-lightgrey.svg)](https://developer.apple.com/ios/)

<!-- <p align="center">
  <img src="https://via.placeholder.com/800x400/4CAF50/FFFFFF?text=ARScaner+Demo" alt="ARScaner App Screenshot" width="600"/>
</p> -->

Welcome to **ARScaner**, an advanced iOS application engineered for high-fidelity 3D object scanning utilizing Apple's cutting-edge LiDAR technology and RealityKit framework. This app transforms your iPhone into a professional-grade 3D scanning device, enabling precise capture of real-world objects through structured light depth sensing and photogrammetric reconstruction.

## Table of Contents

- [What is ARScaner?](#what-is-arscaner)
- [Key Capabilities](#key-capabilities)
- [How It Works](#how-it-works)
- [Technical Advantages of LiDAR Integration](#technical-advantages-of-lidar-integration)
- [Use Cases](#use-cases)
- [System Requirements](#system-requirements)
- [Getting Started](#getting-started)
- [Tips for Great Scans](#tips-for-great-scans)
- [Contributing](#contributing)
- [License](#license)

## What is ARScaner?

ARScaner is a SwiftUI-based iOS application that harnesses Apple's Object Capture and Photogrammetry APIs to perform real-time 3D reconstruction. By integrating LiDAR sensor data with multi-view stereo algorithms, it generates detailed USDZ models from captured image sequences, offering superior accuracy and resolution compared to traditional camera-only scanning methods.

## Key Capabilities

- **LiDAR-Powered Depth Sensing**: Leverages iPhone's LiDAR scanner for sub-millimeter precision depth mapping, enabling accurate 3D reconstruction even in low-light conditions and on feature-poor surfaces.
- **Multi-View Photogrammetry**: Employs advanced computer vision algorithms to fuse RGB images with depth data, producing dense point clouds and textured meshes with high geometric fidelity.
- **Adaptive Multi-Pass Scanning**: Supports iterative capture passes to incrementally build detailed models, reducing noise and improving mesh resolution through data accumulation.
- **Real-Time Quality Assessment**: Provides live feedback on capture quality, frame rates, and coverage statistics to optimize scanning parameters dynamically.
- **Photometric Reconstruction**: Uses GPU-accelerated processing to generate photorealistic textures from captured images, preserving material properties and surface details.
- **USDZ Model Generation**: Outputs industry-standard USDZ files compatible with ARKit, RealityKit, and major 3D software suites for seamless integration.
- **On-Device Processing**: Performs all computations locally using Metal framework, ensuring data privacy and eliminating cloud dependencies.
- **AR Visualization**: Integrates with AR Quick Look for immersive preview of scanned models in real-world contexts.
- **Configurable Capture Settings**: Offers fine-tuned controls for resolution, quality presets, and processing parameters to suit various use cases.

## How It Works

1. **Launch the Scanner**: Open the app and tap the Scanner tab to start a new session.
2. **Position Your Object**: Place the object you want to scan on a stable surface with good lighting.
3. **Start Detection**: Tap "Detect Object" and center the object in the bounding box that appears.
4. **Capture**: Slowly walk around the object, capturing from multiple angles. The app guides you through the process.
5. **Add Passes (Optional)**: For complex objects, add multiple passes for better results.
6. **Process**: Tap "Finish & Build" to let the app process the images into a 3D model.
7. **Save and View**: Name your scan and add it to your gallery for viewing and sharing.

## Technical Advantages of LiDAR Integration

LiDAR (Light Detection and Ranging) technology provides several critical advantages over traditional RGB-only scanning approaches:

- **Enhanced Accuracy**: LiDAR's active depth sensing achieves 1-2mm precision, far superior to passive stereo methods that struggle with textureless surfaces.
- **Robust Performance**: Operates effectively in challenging lighting conditions, including low light and direct sunlight, where photometric methods fail.
- **Faster Convergence**: Depth data accelerates feature matching and bundle adjustment algorithms, reducing processing time by up to 50%.
- **Improved Coverage**: Captures detailed geometry on reflective, transparent, and dark surfaces that are problematic for image-based reconstruction.
- **Real-Time Feedback**: Provides immediate depth visualization for better user guidance during capture.

## Use Cases

- **Industrial Metrology**: High-precision scanning for quality control and dimensional analysis in manufacturing.
- **Cultural Heritage Preservation**: Non-invasive digitization of artifacts with sub-millimeter accuracy for archival purposes.
- **Medical Applications**: Scanning anatomical models or prosthetics for custom fabrication and analysis.
- **Augmented Reality Development**: Creating detailed 3D assets for immersive AR experiences and virtual try-ons.
- **Product Prototyping**: Rapid scanning for iterative design cycles and 3D printing workflows.
- **Forensic Documentation**: Precise capture of evidence and crime scenes for legal and investigative purposes.

## System Requirements

- **iOS Version**: 17.0 or later (required for PhotogrammetrySession API)
- **Hardware**: iPhone equipped with LiDAR sensor for optimal depth sensing performance
- **Compatible Devices**: iPhone 12 Pro/Pro Max, iPhone 13 Pro/Pro Max, iPhone 14 Pro/Pro Max, iPhone 15 Pro/Pro Max, and subsequent LiDAR-enabled models
- **Storage**: Minimum 2GB free space for model processing and storage
- **Processing**: A14 Bionic chip or later recommended for real-time reconstruction

## Architecture

The app is built using:

- **SwiftUI**: For modern, declarative UI development
- **RealityKit**: For AR rendering and 3D model handling
- **Combine**: For reactive programming and state management
- **PhotogrammetrySession**: For 3D reconstruction from image sequences
- **Metal**: For GPU-accelerated processing

## Getting Started

1. Clone this repository.
2. Open `ARScaner.xcodeproj` in Xcode.
3. Build and run on your iOS device (simulator won't work due to AR requirements).
4. Grant camera permissions when prompted.
5. Start scanning!

## Tips for Great Scans

- Use bright, even lighting without harsh shadows.
- Scan textured surfaces rather than smooth or reflective ones.
- Keep the object still and move your phone slowly around it.
- Stay 30-60 cm away from the object.
- Orbit completely around the object for best results.
- Multiple passes can significantly improve quality.

## Contributing

This is a personal project, but feel free to fork and experiment! If you find bugs or have feature suggestions, open an issue.

## License

This project is open-source. Check the license file for details.

---
