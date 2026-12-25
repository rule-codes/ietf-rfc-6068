#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte
    import Coder
    import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`6068`.Mailto.Header: ASCII.Parseable {

        public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
        where Bytes.Element == Byte {
            var input = ArraySlice(bytes)
            self = try IETF.RFC.`6068`.Mailto.Header.coder.parse(&input)
            guard input.isEmpty else {
                throw Error.trailingInput(Scan.text(input))
            }
        }
    }

    extension IETF.RFC.`6068`.Mailto.Header: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            Scan.serialize(value, into: &buffer) { ASCII.Code(unchecked: $0) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            Scan.serialize(value, into: &buffer) { $0 }
        }
    }

    extension IETF.RFC.`6068`.Mailto.Header: CustomStringConvertible {

        public var description: String {
            var bytes: [UInt8] = []
            bytes.reserveCapacity(64)
            Scan.serialize(self, into: &bytes) { $0.bitPattern }
            return String(decoding: bytes, as: UTF8.self)
        }
    }
#endif
