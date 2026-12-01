Telephone is a VoIP SIP softphone for Mac. It allows you to make phone
calls over the Internet or your company network. If your phone line
supports SIP protocol, you can use it on your Mac instead of a
physical phone anywhere you have a decent network connection.

This is a fork of [64characters/Telephone](https://github.com/64characters/Telephone) that adds a desktop
widget with the registration state of each account. See [Status widget](#status-widget-this-fork).

## Building

### Opus

Opus codec is optional.

Download:

    $ curl -O https://archive.mozilla.org/pub/opus/opus-1.3.1.tar.gz
    $ tar xzvf opus-1.3.1.tar.gz
    $ cd opus-1.3.1

Build and install:

    $ ./configure --prefix=/path/to/Telephone/ThirdParty/Opus --disable-shared CFLAGS='-arch arm64 -arch x86_64 -Os -mmacosx-version-min=15.6'
    $ make
    $ make install

### LibreSSL

Download:

    $ curl -O https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/libressl-3.1.5.tar.gz
    $ curl -O https://ftp.openbsd.org/pub/OpenBSD/LibreSSL/libressl-3.1.5.tar.gz.asc
    $ gpg --verify libressl-3.1.5.tar.gz.asc
    $ tar xzvf libressl-3.1.5.tar.gz
    $ cd libressl-3.1.5

Build and install:

    $ ./configure --prefix=/path/to/Telephone/ThirdParty/LibreSSL --disable-shared CFLAGS='-arch arm64 -arch x86_64 -Os -mmacosx-version-min=15.6'
    $ make
    $ make install

### PJSIP

Download:

    $ curl -o pjproject-2.10.tar.gz https://codeload.github.com/pjsip/pjproject/tar.gz/2.10
    $ tar xzvf pjproject-2.10.tar.gz
    $ cd pjproject-2.10

Create `pjlib/include/pj/config_site.h`:

    #define PJSIP_DONT_SWITCH_TO_TCP 1
    #define PJSUA_MAX_ACC 32
    #define PJMEDIA_RTP_PT_TELEPHONE_EVENTS 101
    #define PJ_DNS_MAX_IP_IN_A_REC 32
    #define PJ_DNS_SRV_MAX_ADDR 32
    #define PJSIP_MAX_RESOLVED_ADDRESSES 32
    #define PJ_HAS_IPV6 1

Patch:

    $ patch -p0 -i /path/to/Telephone/ThirdParty/PJSIP/patches/sock_qos_darwin.patch
    $ patch -p0 -i /path/to/Telephone/ThirdParty/PJSIP/patches/os_core_unix.patch
    $ patch -p0 -i /path/to/Telephone/ThirdParty/PJSIP/patches/coreaudio_dev.patch

Build and install (remove `--with-opus` option if you don’t need Opus):

    $ ./configure --prefix=/path/to/Telephone/ThirdParty/PJSIP --with-opus=/path/to/Telephone/ThirdParty/Opus --with-ssl=/path/to/Telephone/ThirdParty/LibreSSL --disable-video --disable-libyuv --disable-libwebrtc --host=arm-apple-darwin CFLAGS='-arch arm64 -arch x86_64 -Os -DNDEBUG -mmacosx-version-min=15.6' CXXFLAGS='-arch arm64 -arch x86_64 -Os -DNDEBUG -mmacosx-version-min=15.6'
    $ make lib
    $ make install

    
Build Telephone.

## Status widget (this fork)

This fork adds a small macOS desktop widget that shows the SIP registration state of each account: registered,
connecting, unavailable or offline. It is useful when the account windows are closed and you want to know that
incoming calls will still ring. The widget is localized in English, German, Russian and Brazilian Portuguese.

The widget lives in `StatusWidget/`. The app publishes state changes from `Telephone/WidgetStatusPublisher.swift`
through an App Group, so the app and the widget must be **signed with the same Apple team**. A free Apple ID
(Personal Team) is enough.

### Requirements

- macOS 15.6 or later, and Xcode.
- An Apple ID added at Xcode > Settings > Apple Accounts, with an Apple Development certificate (select the team,
  then Manage Certificates > + > Apple Development).

### Build and install

1. Build the libraries. This downloads Opus, LibreSSL and PJSIP, checks their SHA-256 and installs them in
   `ThirdParty/`, following the steps in [Building](#building):

        $ scripts/build-dependencies.sh

2. Build the app, signed with your team:

        $ TEAM=$(security find-certificate -c 'Apple Development' -p | openssl x509 -noout -subject -nameopt multiline | awk '/organizationalUnitName/{print $NF}')
        $ xcodebuild -project Telephone.xcodeproj -scheme Telephone -configuration Release \
            -derivedDataPath build CODE_SIGN_IDENTITY="Apple Development" CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM=$TEAM build

3. Copy `build/Build/Products/Release/Telephone.app` to `~/Applications` and open it.
4. Right-click the desktop, choose Edit Widgets, and add **Telephone Accounts**.

### Things to know

- The bundle identifier is `dev.local.TelephoneStatus`, so the app runs beside the App Store build with its own
  settings. Add your accounts again. Passwords stay in the macOS keychain, which asks for permission on first access.
- Do not run both apps at once, or the accounts register twice.
- The App Store does not update this build. Pull and rebuild to update. The pinned library versions are the ones
  upstream uses and are old; review them before relying on this build.
- If the widget says "Open Telephone" while the app is running, the app and the widget were signed by different teams.
- If the app is force-quit or crashes, the widget keeps the last state until the app starts again.

## Contribution

Upstream does not accept pull requests for legal reasons. Issues and
pull requests about the status widget are welcome in this fork.
