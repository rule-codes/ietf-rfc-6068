#if (os(macOS) || os(Linux)) && !DEBUG
    import ASCII
    import Benchmark
    import Byte
    import IETF_RFC_6068
    import Testing

    extension Allocations {
        @Test
        func `Mailto.serialize grows the buffer it writes into once`() {
            let mailto = IETF.RFC.`6068`.Mailto()
            let codes: [ASCII.Code] = [65]
            let bytes: [Byte] = [Byte(bitPattern: 1)]
            Self.record(
                "IETF.RFC.`6068`.Mailto.serialize(_: IETF.RFC.`6068`.Mailto, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer = codes
                IETF.RFC.`6068`.Mailto.serialize(mailto, into: &buffer)
                Benchmark.consume(buffer)
            }
            Self.record(
                "IETF.RFC.`6068`.Mailto.serialize(_: IETF.RFC.`6068`.Mailto, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 1
            ) {
                var buffer = bytes
                IETF.RFC.`6068`.Mailto.serialize(mailto, into: &buffer)
                Benchmark.consume(buffer)
            }
        }
    }
#endif
