#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_5322
    import IETF_RFC_6068
    import Testing

    extension Allocations {
        @Test
        func `Mailto.Coder reads and writes one recipient and one header`() throws {
            let coder = IETF.RFC.`6068`.Mailto.coder
            let bytes = "mailto:jane@example.com?subject=Hello".utf8.map { Byte(bitPattern: $0) }
            let mailto = IETF.RFC.`6068`.Mailto(
                to: [try IETF.RFC.`5322`.Mailbox("jane@example.com")],
                headers: [try .subject("Hello")]
            )
            Self.record("IETF.RFC.`6068`.Mailto.Coder.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`6068`.Mailto.Coder<ArraySlice<Byte>, [Byte]>())
            }
            // CEILING: The result holds a mailbox and a header; the cursor's bytes are gathered and percent-decoded into arrays first.
            Self.record("IETF.RFC.`6068`.Mailto.Coder.parse(_:)", expected: 16) {
                var input = bytes[...]
                do {
                    Benchmark.consume(try coder.parse(&input))
                } catch {}
            }
            // CEILING: The buffer passed in is empty and grows as the bytes are appended.
            Self.record("IETF.RFC.`6068`.Mailto.Coder.serialize(_:into:)", expected: 4) {
                var buffer: [Byte] = []
                do {
                    try coder.serialize(mailto, into: &buffer)
                } catch {}
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Mailto.Header.Coder reads and writes a name and a value`() throws {
            let coder = IETF.RFC.`6068`.Mailto.Header.coder
            let bytes = "subject=Hello".utf8.map { Byte(bitPattern: $0) }
            let header = try IETF.RFC.`6068`.Mailto.Header.subject("Hello")
            Self.record("IETF.RFC.`6068`.Mailto.Header.Coder.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`6068`.Mailto.Header.Coder<ArraySlice<Byte>, [Byte]>())
            }
            // CEILING: The field is gathered from the cursor into an array, and name and value are each decoded into one.
            Self.record("IETF.RFC.`6068`.Mailto.Header.Coder.parse(_:)", expected: 4) {
                var input = bytes[...]
                do {
                    Benchmark.consume(try coder.parse(&input))
                } catch {}
            }
            // CEILING: The buffer passed in is empty and grows as the bytes are appended.
            Self.record("IETF.RFC.`6068`.Mailto.Header.Coder.serialize(_:into:)", expected: 2) {
                var buffer: [Byte] = []
                do {
                    try coder.serialize(header, into: &buffer)
                } catch {}
                Benchmark.consume(buffer)
            }
        }
    }
#endif
