import Foundation

struct PodcastMeta {
    var feedURL: String
    var title: String = ""
    var description: String = ""
    var artworkURL: String?
    var author: String?
}

struct EpisodeMeta {
    var guid: String
    var title: String = ""
    var description: String = ""
    var audioURL: String = ""
    var publishDate: Date?
    var duration: TimeInterval?
}

final class RSSParser: NSObject, XMLParserDelegate {
    private(set) var podcastMeta: PodcastMeta
    private(set) var episodes: [EpisodeMeta] = []

    private var currentText = ""
    private var insideItem = false
    private var currentEpisode: EpisodeMeta?

    private static let rfc2822Formatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        return df
    }()

    init(feedURL: String) {
        self.podcastMeta = PodcastMeta(feedURL: feedURL)
    }

    func parse(data: Data) -> Bool {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.shouldProcessNamespaces = true
        parser.shouldReportNamespacePrefixes = false
        return parser.parse()
    }

    // MARK: - XMLParserDelegate

    func parser(_ parser: XMLParser,
                didStartElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?,
                attributes: [String: String] = [:]) {
        currentText = ""
        let localName = localPart(qName ?? elementName)

        switch localName {
        case "item":
            insideItem = true
            currentEpisode = EpisodeMeta(guid: UUID().uuidString)
        case "image":
            // Handle both <image> and <itunes:image href="">
            if let href = attributes["href"] {
                if insideItem {
                    // episode-level artwork (not stored on Episode model currently, skip)
                } else {
                    podcastMeta.artworkURL = href
                }
            }
        case "enclosure":
            if let url = attributes["url"], !url.isEmpty {
                currentEpisode?.audioURL = url
            }
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        currentText += string
    }

    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        if let str = String(data: CDATABlock, encoding: .utf8) {
            currentText += str
        }
    }

    func parser(_ parser: XMLParser,
                didEndElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?) {
        let text = currentText.trimmingCharacters(in: .whitespacesAndNewlines)
        let localName = localPart(qName ?? elementName)

        if insideItem {
            switch localName {
            case "title":
                currentEpisode?.title = text
            case "description":
                if !(currentEpisode?.description.isEmpty ?? true) { break }
                currentEpisode?.description = text
            case "encoded":        // content:encoded
                currentEpisode?.description = text
            case "guid":
                if !text.isEmpty { currentEpisode?.guid = text }
            case "pubDate":
                currentEpisode?.publishDate = Self.rfc2822Formatter.date(from: text)
            case "duration":       // itunes:duration
                currentEpisode?.duration = parseDuration(text)
            case "url":            // sometimes audio URL is in <url> inside <enclosure>
                if currentEpisode?.audioURL.isEmpty ?? true, text.hasPrefix("http") {
                    currentEpisode?.audioURL = text
                }
            case "item":
                insideItem = false
                if let ep = currentEpisode, !ep.audioURL.isEmpty {
                    episodes.append(ep)
                }
                currentEpisode = nil
            default:
                break
            }
        } else {
            switch localName {
            case "title":
                if podcastMeta.title.isEmpty { podcastMeta.title = text }
            case "description":
                if podcastMeta.description.isEmpty { podcastMeta.description = text }
            case "summary":        // itunes:summary
                if podcastMeta.description.isEmpty { podcastMeta.description = text }
            case "author":         // itunes:author
                podcastMeta.author = text
            case "url":            // <image><url> channel artwork
                if podcastMeta.artworkURL == nil, text.hasPrefix("http") {
                    podcastMeta.artworkURL = text
                }
            default:
                break
            }
        }
        currentText = ""
    }

    // MARK: - Helpers

    private func localPart(_ qualifiedName: String) -> String {
        if let colon = qualifiedName.lastIndex(of: ":") {
            return String(qualifiedName[qualifiedName.index(after: colon)...])
        }
        return qualifiedName
    }

    private func parseDuration(_ string: String) -> TimeInterval {
        // Handle HH:MM:SS, MM:SS, or raw seconds
        let parts = string.split(separator: ":").compactMap { Double($0) }
        switch parts.count {
        case 3: return parts[0] * 3600 + parts[1] * 60 + parts[2]
        case 2: return parts[0] * 60 + parts[1]
        case 1: return parts[0]
        default: return Double(string) ?? 0
        }
    }
}
