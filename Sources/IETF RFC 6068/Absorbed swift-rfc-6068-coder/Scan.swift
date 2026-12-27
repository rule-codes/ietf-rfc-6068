#if Coder
    import ASCII
    import Byte
    import Cursor
    import IETF_RFC_3986
    import IETF_RFC_5322

    enum Scan {
    }

    extension Scan {
        static func consume<Input: Cursor.`Protocol`<Byte, Never>>(_ expected: Byte, _ input: inout Input) -> Bool {
            let mark = input.checkpoint
            guard let byte = input.next(), byte == expected else {
                input.seek(to: mark)
                return false
            }
            return true
        }

        static func consume<Input: Cursor.`Protocol`<Byte, Never>>(
            caseInsensitive literal: String,
            _ input: inout Input
        ) -> Bool {
            let mark = input.checkpoint
            for expected in literal.utf8 {
                guard let byte = input.next(), Self.lowercased(byte) == Self.lowercased(Byte(bitPattern: expected)) else {
                    input.seek(to: mark)
                    return false
                }
            }
            return true
        }

        static func lowercased(_ byte: Byte) -> Byte {
            Byte(bitPattern: IETF.RFC.`6068`.Mailto.Header.lowered(byte.bitPattern))
        }

        static func code(_ byte: Byte) -> ASCII.Code {
            ASCII.Code(unchecked: Byte(bitPattern: byte.bitPattern & 0x7F))
        }

        static func isTerminator(_ byte: Byte) -> Bool {
            let code = byte.bitPattern
            return code <= 0x20 || code == 0x7F || code == 0x23
        }

        static func text(_ bytes: some Swift::Collection<Byte>) -> String {
            String(decoding: bytes.lazy.map(\.bitPattern), as: UTF8.self)
        }

        static func decoded(_ bytes: some Swift::Collection<Byte>) -> String {
            String(decoding: IETF.RFC.`3986`.percentDecode(bytes.lazy.map(\.bitPattern)), as: UTF8.self)
        }

        static func encode<Buffer: RangeReplaceableCollection>(
            _ string: String,
            allowing allowed: IETF.RFC.`3986`.ByteSet,
            into buffer: inout Buffer,
            as element: (Byte) -> Buffer.Element
        ) {
            IETF.RFC.`3986`.percentEncode(string.utf8, allowing: allowed) { byte in
                buffer.append(element(Byte(bitPattern: byte)))
            }
        }

        static func append<Buffer: RangeReplaceableCollection>(
            _ string: String,
            into buffer: inout Buffer,
            as element: (Byte) -> Buffer.Element
        ) {
            for byte in string.utf8 {
                buffer.append(element(Byte(bitPattern: byte)))
            }
        }
    }

    extension Scan {
        static func serialize<Buffer: RangeReplaceableCollection>(
            _ header: IETF.RFC.`6068`.Mailto.Header,
            into buffer: inout Buffer,
            as element: (Byte) -> Buffer.Element
        ) {
            Self.encode(header.name, allowing: IETF.RFC.`6068`.ByteSet.qchar, into: &buffer, as: element)
            buffer.append(element(Byte(bitPattern: 0x3D)))
            Self.encode(header.value, allowing: IETF.RFC.`6068`.ByteSet.qchar, into: &buffer, as: element)
        }

        static func serialize<Buffer: RangeReplaceableCollection>(
            _ mailto: IETF.RFC.`6068`.Mailto,
            into buffer: inout Buffer,
            as element: (Byte) -> Buffer.Element
        ) {
            Self.append("mailto:", into: &buffer, as: element)

            for (index, mailbox) in mailto.to.enumerated() {
                if index > 0 {
                    buffer.append(element(Byte(bitPattern: 0x2C)))
                }
                Self.encode(mailbox.localPart.description, allowing: IETF.RFC.`6068`.ByteSet.addrSpec, into: &buffer, as: element)
                buffer.append(element(Byte(bitPattern: 0x40)))
                Self.encode(mailbox.domain.name, allowing: IETF.RFC.`6068`.ByteSet.addrSpec, into: &buffer, as: element)
            }

            guard !mailto.headers.isEmpty else { return }
            buffer.append(element(Byte(bitPattern: 0x3F)))

            for (index, header) in mailto.headers.enumerated() {
                if index > 0 {
                    buffer.append(element(Byte(bitPattern: 0x26)))
                }
                Self.serialize(header, into: &buffer, as: element)
            }
        }
    }
#endif
