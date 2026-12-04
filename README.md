# GossipStack Showcase

A minimal SwiftUI demo app showcasing the integration of the [GossipStack iOS SDK](https://github.com/gossipstack/gossipstack-ios).

GossipStack provides drop-in social feature SDKs for web and mobile applications. This app demonstrates both the **Chronicle** social feed solution through `GSKChronicleView` and the **Echo** commenting solution through `GSKEchoView` and `GSKEchoPreview` components.

## 📱 Screenshots

<p align="center">
  <img src="https://static.gossipstack.com/github/media/gs-showcase-img-1x.webp" width="400" alt="GSKChronicleView + Custom Widget" />
  <img src="https://static.gossipstack.com/github/media/gs-showcase-img-2x.webp" width="400" alt="GSKChronicleView + Custom Ad View" />
</p>

- iOS 18.6 or later
- Xcode 27 or later
- Swift 5.9 or later
- Swift Package Manager
- A GossipStack account with an active **Echo** and/or **Chronicle** subscription

> Don't have an account yet? Head over to dashboard.gossipstack.com, create your account,
set up a project, and subscribe to Echo (commenting) or Chronicle (social feed).
Your app-id and project-id will be available in the dashboard once your application is created.

## ⚙️ Installation

1. Clone this repository:
   ```bash
   git clone https://github.com/gossipstack/gossipstack-ios-demo.git
   cd gossipstack-ios-demo/Showcase
   ```

2. Open the project:
   ```bash
   open -a xcode Showcase.xcodeproj
   ```

3. Xcode will resolve the GossipStack SDK package automatically via Swift Package Manager.

## 🔧 Configuration

Before running the app, open `PageContext.swift` and replace the placeholder values with your own configuration from the [GossipStack dashboard](https://dashboard.gossipstack.com):

```swift
// PageContext.swift

static let demo = PageContext(
    projectId: "__YOUR_PROJECT_ID__",
    appId: "__YOUR_APP_ID__",
    pageId: "__YOUR_PAGE_ID__",
    canonicalURL: "https://yourdomain.com/posts/your-web-link-to-post-id-123",
    template: .threaded,
    displayAsPreviewCarousel: false)

    ...

// MockAuthService.swift

// Replace these with the values your backend returns for the signed-in user.
// Your backend must sign the ssoUser payload with your GSK SSO private key.
// See: https://docs.gossipstack.com/single-sign-on
ssoUser: "__REPLACE_WITH_BACKEND_SIGNED_SSO_USER__"
ssoHash: "__REPLACE_WITH_BACKEND_SIGNED_SSO_HASH__"

```

Build and run.

## 📖 Documentation

For the full iOS integration guide, theming, localization, and advanced configuration, visit the official documentation:

**[iOS SDK — Echo & Chronicle Installation](https://docs.gossipstack.com/echo-chronicle-installation-ios)**

## License

This demo app is provided under the [MIT License](LICENSE). The GossipStack SDK is proprietary and subject to its own [license terms](https://github.com/gossipstack/gossipstack-ios/blob/main/LICENSE).
