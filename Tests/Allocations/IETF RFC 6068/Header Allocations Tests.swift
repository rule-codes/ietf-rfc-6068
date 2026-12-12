#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_6068
    import Testing

    extension Allocations {
        @Test
        func `Mailto.Header compares and hashes without regard to case`() throws {
            let header = try IETF.RFC.`6068`.Mailto.Header(name: "Subject", value: "Hello")
            let other = try IETF.RFC.`6068`.Mailto.Header(name: "subject", value: "Hello")
            Self.record("IETF.RFC.`6068`.Mailto.Header.==(_:_:)", expected: 0) { Benchmark.consume(header == other) }
            Self.record("IETF.RFC.`6068`.Mailto.Header.hash(into:)", expected: 0) {
                var hasher = Hasher()
                header.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }
    }
#endif
