# GossipStack Showcase

A minimal SwiftUI demo app showcasing the integration of the [GossipStack iOS SDK](https://github.com/gossipstack/gossipstack-ios).

GossipStack provides drop-in social feature SDKs for web and mobile applications. This app demonstrates the **Echo** commenting solution through `GSKEchoView` and `GSKEchoPreview` components.

## 📱 Screenshots

<p align="center">
  <img src="https://static.gossipstack.com/github/media/gs-showcase-img-1.webp" width="400" alt="Echo View" />
  <img src="https://static.gossipstack.com/github/media/gs-showcase-img-3.webp" width="400" alt="Echo Preview" />
  <img src="https://static.gossipstack.com/github/media/gs-showcase-img-2.webp" width="400" alt="Echo Thread" />
  <img src="https://static.gossipstack.com/github/media/gs-showcase-img-4.webp" width="400" alt="Echo Composer" />
</p>


- iOS 18.6 or later
- Xcode 26.2 or later
- Swift 5.9 or later
- CocoaPods (or Swift Package Manager)
- A GossipStack account with an active **Echo** subscription

> Don't have an account yet? Head over to dashboard.gossipstack.com, create your account,
set up a project, and subscribe to Echo (commenting) or Chronicle (social feed).
Your app-id and project-id will be available in the dashboard once your application is created.

## ⚙️ Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/gossipstack/gossipstack-ios-demo.git
   cd gossipstack-ios-demo/Showcase
   ```

2. Install dependencies:
   ```bash
   pod install
   ```

3. Open the workspace:
   ```bash
   open -a xcode Showcase.xcworkspace
   ```

## 🔧 Configuration

Before running the app, open `PageContext.swift` and replace the placeholder values with your own configuration from the [GossipStack dashboard](https://dashboard.gossipstack.com):

```swift
static let demo = PageContext(
    projectId: "__YOUR_PROJECT_ID__",
    appId: "__YOUR_APP_ID__",
    pageId: "__YOUR_PAGE_ID__",
    canonicalURL: "https://yourdomain.com/posts/your-web-link-to-post-id-123",
    template: .threaded,
    displayAsPreviewCarousel: false
)
```

Build and run.

## 📖 Documentation

For the full iOS integration guide, theming, localization, and advanced configuration, visit the official documentation:

**[Echo iOS SDK Documentation →](https://docs.gossipstack.com/echo-installation-ios)**

## ⚠️ Troubleshooting

If you encounter a `sandbox: rsync deny` error during build, set **Build Settings → User Script Sandboxing** (`ENABLE_USER_SCRIPT_SANDBOXING`) to `No`.

## License

This demo app is provided under the [MIT License](LICENSE). The GossipStack SDK is proprietary and subject to its own [license terms](https://github.com/gossipstack/gossipstack-ios/blob/main/LICENSE).
