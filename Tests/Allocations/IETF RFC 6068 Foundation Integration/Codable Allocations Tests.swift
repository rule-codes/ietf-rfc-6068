#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_5322
    import IETF_RFC_6068
    import IETF_RFC_6068_Foundation_Integration
    import Testing

    extension Allocations {
        @Test
        func `Mailto.Header codes as its name and value`() throws {
            let header = try IETF.RFC.`6068`.Mailto.Header.subject("Hello")
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
            let encoded = try encoder.encode(header)
            Self.record("IETF.RFC.`6068`.Mailto.Header.encode(to:)", expected: 10) {
                do {
                    Benchmark.consume(try encoder.encode(header))
                } catch {}
            }
            Self.record("IETF.RFC.`6068`.Mailto.Header.init(from:)", expected: 11) {
                do {
                    Benchmark.consume(try decoder.decode(IETF.RFC.`6068`.Mailto.Header.self, from: encoded))
                } catch {}
            }
        }

        @Test
        func `Mailto codes as its recipients and headers`() throws {
            let mailto = IETF.RFC.`6068`.Mailto(
                to: [try IETF.RFC.`5322`.Mailbox("jane@example.com")],
                headers: [try .subject("Hello")]
            )
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
            let encoded = try encoder.encode(mailto)
            Self.record("IETF.RFC.`6068`.Mailto.encode(to:)", expected: 27) {
                do {
                    Benchmark.consume(try encoder.encode(mailto))
                } catch {}
            }
            Self.record("IETF.RFC.`6068`.Mailto.init(from:)", expected: 81) {
                do {
                    Benchmark.consume(try decoder.decode(IETF.RFC.`6068`.Mailto.self, from: encoded))
                } catch {}
            }
        }
    }
#endif
