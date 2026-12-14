import SwiftUI
import Textual

struct MarkdownTextView: View {
    let text: String

    var body: some View {
        StructuredText(markdown: text)
            .font(.system(size: 16))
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

        ### List

        - First item
        - Second item
        - Third item with a [link](https://example.com)

        ### Code Block

        ```swift
        func greet(name: String) -> String {
            return "Hello, \\(name)!"
        }
        ```

        ### Table

        | Feature | Status |
        |---------|--------|
        | Markdown | Supported |
        | Tables | Supported |
        | Code | Supported |

        ---

        > This is a blockquote with some wisdom.

        That's all folks!
        """)
        .padding()
    }
}
