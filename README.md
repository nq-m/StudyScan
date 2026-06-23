# ScanLog

This project is the completed version of the ScanLog application for Module 6 of the Mobile Application Development course.

The project includes:

* A journal entry model for saved entries
* A local storage helper for saving and loading data
* A text recognition service using Apple's Vision framework
* A view model for managing app state and connecting the logic to the interface
* Photo library image selection using PhotosPicker
* iOS-focused setup for building and testing the native SwiftUI version of the app

Throughout the module, you will implement:

* Journal entry model
* Local data persistence using UserDefaults
* Storage helper for saving and loading journal entries
* State management using ObservableObject and @Published
* View model ownership using @StateObject
* Image selection from the photo library
* Text recognition using the Vision framework
* Editable extracted text area
* Save Entry feature
* Saved journal entries interface
* Delete entry feature
* Reusable entry card view
* Basic loading, scanning, empty, and error states

This version uses PhotosPicker for photo library selection. No manual photo library permission is required because the user chooses the specific image to share with the app.

Camera support is not included in this version. Camera access in SwiftUI requires wrapping UIKit's camera picker, which is outside the focus of this module.

Before starting, open the project in Xcode.

Once the project is ready, open the main app file and run the application on an iOS simulator or physical device.
