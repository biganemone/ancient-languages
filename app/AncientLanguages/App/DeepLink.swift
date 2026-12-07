import Foundation
import Observation

/// Links into the reader from other apps (Greek Tutor sends its learners to the Anabasis):
///
///     ancientlanguages://read/<work URN or its last part>/<citation>
///     ancientlanguages://read/tlg0032.tlg006/1.1.1          Xenophon, Anabasis 1.1.1
///     ancientlanguages://read/urn:cts:greekLit:tlg0012.tlg001/1.1   Iliad 1.1
///
/// The citation is anything the Go To sheet accepts for that work ("1.30", "5d", "6.237"); without
/// one the work opens where the reader left it. A text that isn't in the library is reported.
@MainActor @Observable
final class DeepLinks {
    struct Request: Equatable, Identifiable {
        let work: String        // a CTS URN, or the part after the last colon ("tlg0032.tlg006")
        let citation: String?
        /// Each link is its own: the same one opened twice jumps twice.
        var id = UUID()
    }

    /// The link waiting to be opened by the Read tab.
    var pending: Request?

    static func parse(_ url: URL) -> Request? {
        guard url.scheme?.lowercased() == "ancientlanguages", url.host?.lowercased() == "read" else { return nil }
        let parts = url.path.split(separator: "/", omittingEmptySubsequences: true).map {
            String($0).removingPercentEncoding ?? String($0)
        }
        guard let work = parts.first, !work.isEmpty else { return nil }
        return Request(work: work, citation: parts.count > 1 ? parts[1] : nil)
    }

    /// The library's work a request names: by full URN, else by its last component.
    static func work(for request: Request, in works: [Work]) -> Work? {
        works.first { $0.urn == request.work }
            ?? works.first { $0.urn.split(separator: ":").last.map(String.init) == request.work }
    }
}
