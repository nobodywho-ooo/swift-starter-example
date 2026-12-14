import SwiftUI
import Textual

struct MarkdownTextView: View {
    let text: String

    var body: some View {
        StructuredText(markdown: text)
            .font(.system(size: 14))
            .textual.textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ScrollView {
        MarkdownTextView(text: """
        # Heading 1

        ## Heading 2

        This is a paragraph with **bold**, *italic*, and `inline code`.

        ```swift
        func greet(name: String) -> String {
            return "Hello, \\(name)!"
        }
        ```
        """)
        .padding()
    }
}
