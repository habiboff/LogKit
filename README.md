# LogKit

A lightweight debug logging framework for iOS. Automatically logs screen transitions and network requests. Only runs in `DEBUG` mode — zero impact on release builds.

---

## Requirements

- iOS 15+
- Swift 5.9+
- Xcode 15+

---

## Installation

### Swift Package Manager

In Xcode: **File → Add Package Dependencies**

```
https://github.com/yourusername/LogKit
```

---

## Setup

In `AppDelegate.swift`, call `LogKit.start()` inside `application(_:didFinishLaunchingWithOptions:)`:

```swift
import LogKit

func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    LogKit.start()
    return true
}
```

Default configuration enables both network and screen logging with `ConsoleOutput` and `OSLogOutput`.

---

## Configuration

```swift
LogKit.start(with: LogKit.Configuration(
    enableNetwork: true,
    screenTracking: .swizzling,
    outputs: [ConsoleOutput(), OSLogOutput()]
))
```

### Screen Tracking Modes

| Mode | Description |
|---|---|
| `.swizzling` | Automatically tracks all screens via method swizzling. No changes needed in your ViewControllers. |
| `.baseClass` | Inherit from `LogKitBaseViewController` in your ViewControllers manually. |
| `.both` | Both methods are active. |

---

## Network Logging

### URLSession.shared

If you use `URLSession.shared`, no additional setup is needed. LogKit registers itself automatically.

### Custom URLSession

If you use a custom `URLSession`, add `LogKitNetworkInterceptor` to your session configuration:

```swift
let configuration = URLSessionConfiguration.default
configuration.protocolClasses = [LogKitNetworkInterceptor.self]
let session = URLSession(configuration: configuration, delegate: self, delegateQueue: .main)
```

### What Gets Logged

Each network request logs the following:

```
--------------------- NETWORK ---------------------

URL: https://api.example.com/endpoint
Method: POST
Status Code: 200
Duration: 342 ms

-------------------------- HEADERS --------------------
[Content-Type: application/json]
[Authorization: Bearer xxx]

-------------------------- Request Body --------------------
{
  "query" : "example"
}

-------------------------- Response Body --------------------
{
  "result" : "success"
}
```

### Status Code Levels

| Range | Log Level |
|---|---|
| 2xx | 🌐 NETWORK |
| 3xx | ⚠️ WARNING |
| 4xx | ⚠️ WARNING |
| 5xx | 🔴 ERROR |

### Response Body

LogKit automatically detects the response format:

- If the response is JSON, it is displayed in pretty printed format.
- If the response is plain text or any other format, it is displayed as-is.

### Decode Errors

If a `DecodingError` occurs, LogKit logs the full detail including the coding path:

```
--------------------- NETWORK ERROR ---------------------

URL: https://api.example.com/endpoint
Error: The data couldn't be read because it is missing.

-------------------------- Decode Detail --------------------
Key 'userId' not found: No value associated with key
CodingPath: [CodingKeys(stringValue: "user")]
```

---

## Screen Logging

When a screen appears, LogKit logs its class name:

```
[06/30/2026 14:35] 📱 SCREEN : HomeViewController
```

System ViewControllers (`UINavigationController`, `UITabBarController`, etc.) are automatically filtered out.

### Base Class Mode

If you prefer not to use swizzling, set `screenTracking: .baseClass` and inherit from `LogKitBaseViewController`:

```swift
class HomeViewController: LogKitBaseViewController {
    // viewDidAppear and viewDidDisappear are logged automatically
}
```

---

## Manual Logging

You can log custom messages anywhere in your app:

```swift
LogKitLogger.shared.log("User tapped purchase button", level: .info)
LogKitLogger.shared.log("Token refresh failed", level: .warning)
LogKitLogger.shared.log("Critical failure in payment flow", level: .error)
```

### Log Levels

| Level | Usage |
|---|---|
| `.info` | General information |
| `.warning` | Non-critical issues |
| `.error` | Failures and critical issues |
| `.network` | Network requests (used internally) |
| `.screen` | Screen transitions (used internally) |

---

## Custom Output

Implement the `LogOutput` protocol to create your own output target:

```swift
final class FileOutput: LogOutput {
    func write(level: LogLevel, message: String, file: String, line: Int) {
        // Write to disk, remote server, etc.
    }
}

LogKit.start(with: LogKit.Configuration(
    outputs: [ConsoleOutput(), FileOutput()]
))
```


## Important Notes

- LogKit only runs in `DEBUG` mode. All logging is wrapped in `#if DEBUG` — nothing executes in release builds.
- Swizzling runs once at app launch. Calling `LogKit.start()` more than once will cause duplicate logs.
- `lastLoggedScreen` prevents the same screen from being logged twice in a row.
