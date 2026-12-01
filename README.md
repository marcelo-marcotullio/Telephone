Telephone is a VoIP SIP softphone for Mac. It allows you to make phone
calls over the Internet or your company network. If your phone line
supports SIP protocol, you can use it on your Mac instead of a
physical phone anywhere you have a decent network connection.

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

This fork adds a small macOS desktop widget, **Ramais**, that shows the SIP registration state of each account
(registered, connecting, unavailable, offline). It lives in `StatusWidget/`; the app publishes state changes through
`Telephone/WidgetStatusPublisher.swift`.

The widget reads the state through an App Group, so the app and the widget must be **signed with the same Apple
team**. A free Apple ID (Personal Team) is enough; no paid developer account is needed.

### Build and install

1. Install Xcode (macOS 15.6 or later) and sign in at Xcode > Settings > Apple Accounts. Select your team and use
   Manage Certificates > + > Apple Development to create a certificate.
2. Build Opus, LibreSSL and PJSIP as described in [Building](#building). Run `make lib` for PJSIP and do not run
   `make dep`; it fails with the universal `-arch` flags.
3. Find your team ID and build:

        $ TEAM=$(security find-certificate -c 'Apple Development' -p | openssl x509 -noout -subject -nameopt multiline | awk '/organizationalUnitName/{print $NF}')
        $ xcodebuild -project Telephone.xcodeproj -scheme Telephone -configuration Release \
            -derivedDataPath build CODE_SIGN_IDENTITY="Apple Development" CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM=$TEAM build

4. Copy `build/Build/Products/Release/Telephone.app` to `~/Applications` and open it.
5. Right-click the desktop > Edit Widgets > **Ramais**, and add the small widget.

### Things to know

- The bundle identifier is `dev.local.TelephoneStatus`, so it runs beside the App Store build with its own settings.
  Add your accounts again, or copy them from the old preferences. Passwords stay in the macOS keychain, which asks
  for permission on first access.
- Do not run both apps at once; the accounts would register twice.
- It is not updated by the App Store. Pull and rebuild to update, and review the age of the bundled library versions.
- If the widget shows "Abra o Telephone", the signing team differs between app and widget, or the app has not started.

## Contribution

For the legal reasons, pull requests are not accepted. Please feel
free to share your thoughts and ideas by commenting on the issues.
