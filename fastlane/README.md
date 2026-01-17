fastlane documentation
================
# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```
xcode-select --install
```

Install _fastlane_ using
```
[sudo] gem install fastlane -NV
```
or alternatively using `brew install fastlane`

# Available Actions
## iOS
### ios register_new_device
```
fastlane ios register_new_device
```
Register new device
### ios beta
```
fastlane ios beta
```
Upload new build to Testflight
### ios release
```
fastlane ios release
```
Release a new version to the App Store
### ios generate_match
```
fastlane ios generate_match
```
Generate new certificates & profiles for development & appstore
### ios nuke_all
```
fastlane ios nuke_all
```
Nuke all certificates & profiles for development & appstore
### ios bump
```
fastlane ios bump
```
Bump verison number and commit changes
### ios refresh_dsyms
```
fastlane ios refresh_dsyms
```
Download dsyms from App Store Connect and upload to Crashlytics

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.
More information about fastlane can be found on [fastlane.tools](https://fastlane.tools).
The documentation of fastlane can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
