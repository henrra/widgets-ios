/// L'état du ciel, d'après le code météo de l'OMM.
public struct Sky: Equatable, Sendable {
    public enum Kind: CaseIterable, Sendable {
        case clear, partly, cloud, fog, drizzle, rain, snow, storm
    }

    public let kind: Kind
    /// Le mot affiché ou lu par VoiceOver, par exemple « Peu nuageux ».
    public let name: String

    public init(kind: Kind, name: String) {
        self.kind = kind
        self.name = name
    }

    public init(code: Int) {
        switch code {
        case ...0: self.init(kind: .clear, name: "Dégagé")
        case 1...2: self.init(kind: .partly, name: "Peu nuageux")
        case 3: self.init(kind: .cloud, name: "Couvert")
        case 4...48: self.init(kind: .fog, name: "Brouillard")
        case 49...57: self.init(kind: .drizzle, name: "Bruine")
        case 65, 67: self.init(kind: .rain, name: "Forte pluie")
        case 58...66: self.init(kind: .rain, name: "Pluie")
        case 68...77: self.init(kind: .snow, name: "Neige")
        case 78...82: self.init(kind: .rain, name: "Averses")
        case 83...86: self.init(kind: .snow, name: "Neige")
        default: self.init(kind: .storm, name: "Orage")
        }
    }
}
