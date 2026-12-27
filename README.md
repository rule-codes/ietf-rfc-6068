# ietf-rfc-6068

An independent implementation of IETF RFC 6068. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to build, read or write a mailto: URI.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6068", branch: "main")`
- `.product(name: "IETF RFC 6068", package: "ietf-rfc-6068")`
- `.product(name: "IETF RFC 6068 Foundation Integration", package: "ietf-rfc-6068")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 6068` (library)
- `IETF RFC 6068 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_6068

- `IETF.RFC.6068` (enum)
- `IETF.RFC.6068.ByteSet` (enum)
- `IETF.RFC.6068.Mailto` (struct)
- `IETF.RFC.6068.Mailto.Coder` (struct)
- `IETF.RFC.6068.Mailto.Coder.Failure` (typealias)
- `IETF.RFC.6068.Mailto.Coder.Output` (typealias)
- `IETF.RFC.6068.Mailto.Error` (enum)
- `IETF.RFC.6068.Mailto.Header` (struct)
- `IETF.RFC.6068.Mailto.Header.Coder` (struct)
- `IETF.RFC.6068.Mailto.Header.Coder.Failure` (typealias)
- `IETF.RFC.6068.Mailto.Header.Coder.Output` (typealias)
- `IETF.RFC.6068.Mailto.Header.Error` (enum)
