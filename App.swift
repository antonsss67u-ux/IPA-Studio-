import SwiftUI
struct Project: Decodable {
    let name: String
    let description: String
    let kind: String
    let color: String
    static let current: Project = {
        guard let url = Bundle.main.url(forResource: "project", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let project = try? JSONDecoder().decode(Project.self, from: data)
        else { return Project(name: "IPA Studio", description: "", kind: "notes", color: "#557CFF") }
        return project
    }()
    var tint: Color {
        let n = UInt32(color.dropFirst(), radix: 16) ?? 0x557CFF
        return Color(red: Double((n >> 16) & 255)/255, green: Double((n >> 8) & 255)/255, blue: Double(n & 255)/255)
    }
}
@main struct StudioApp: App {
    var body: some Scene { WindowGroup { MainView() } }
}
struct MainView: View {
    let p = Project.current
    @AppStorage("note") var note = ""
    @AppStorage("count") var count = 0
    @AppStorage("tasks") var tasksData = ""
    @State var task = ""
    var tasks: [String] { (try? JSONDecoder().decode([String].self, from: Data(tasksData.utf8))) ?? [] }
    func save(_ items: [String]) { if let d = try? JSONEncoder().encode(items) { tasksData = String(decoding: d, as: UTF8.self) } }
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text(p.description).foregroundStyle(.secondary)
                switch p.kind {
                case "notes":
                    TextEditor(text: $note).padding(10).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                case "tasks":
                    HStack { TextField("Новая задача", text: $task).textFieldStyle(.roundedBorder)
                        Button { if !task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { save(tasks + [task]); task = "" } } label: { Image(systemName: "plus.circle.fill").font(.title2) }
                    }
                    List {
                        ForEach(Array(tasks.enumerated()), id: \.offset) { item in Text(item.element) }
                            .onDelete { offsets in var a = tasks; a.remove(atOffsets: offsets); save(a) }
                    }.listStyle(.plain)
                case "counter":
                    Spacer()
                    Text("\(count)").font(.system(size: 76, weight: .bold, design: .rounded)).frame(maxWidth: .infinity)
                    HStack { Button("−") { count -= 1 }; Spacer(); Button("+") { count += 1 } }.font(.largeTitle).buttonStyle(.borderedProminent)
                    Button("Сбросить") { count = 0 }.frame(maxWidth: .infinity)
                    Spacer()
                default:
                    ScrollView { Text(p.description).frame(maxWidth: .infinity, alignment: .leading) }
                }
            }.padding(24).navigationTitle(p.name)
        }.tint(p.tint)
    }
}
