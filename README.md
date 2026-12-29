# ietf-rfc-5915

An independent implementation of IETF RFC 5915. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need an elliptic-curve private key, as RFC 5915 defines it: ECPrivateKey, with its named curve and its public point.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5915", branch: "main")`
- `.product(name: "IETF RFC 5915", package: "ietf-rfc-5915")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5915` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5915

- `IETF.RFC.5915` (enum)
- `IETF.RFC.5915.ECPrivateKey` (struct)
- `IETF.RFC.5915.ECPrivateKey.Version` (enum)
