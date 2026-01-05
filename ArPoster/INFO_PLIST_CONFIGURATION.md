# Required Info.plist Entries

Add these entries to your project's Info.plist file:

## Camera Usage (Required for AR)
```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for AR wall detection and poster placement</string>
```

## Photo Library Usage (Required for Image Selection)
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library access is required to select images for posters</string>
```

## AR Kit Configuration (Automatically handled by ARKit)
```xml
<key>UIRequiredDeviceCapabilities</key>
<array>
    <string>arkit</string>
</array>
```

## Status Bar (Optional - if you want to hide status bar during AR)
```xml
<key>UIStatusBarHidden</key>
<false/>
<key>UIViewControllerBasedStatusBarAppearance</key>
<false/>
```

## Full Example Info.plist Snippet

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Your existing keys... -->
    
    <key>NSCameraUsageDescription</key>
    <string>Camera access is required for AR wall detection and poster placement</string>
    
    <key>NSPhotoLibraryUsageDescription</key>
    <string>Photo library access is required to select images for posters</string>
    
    <key>UIRequiredDeviceCapabilities</key>
    <array>
        <string>arkit</string>
    </array>
</dict>
</plist>
```
