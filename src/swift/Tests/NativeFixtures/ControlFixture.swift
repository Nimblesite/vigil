// [UI-HOST] Shared synthetic protocol envelopes; no application policy.
enum ControlFixture {
    static let theme = ##"{"tokens":[{"name":"primary","light":"#101010","dark":"#EFEFEF"},{"name":"secondary","light":"#404040","dark":"#CCCCCC"},{"name":"canvas","light":"#FFFFFF","dark":"#101010"},{"name":"inset","light":"#EEEEEE","dark":"#202020"},{"name":"accent","light":"#207040","dark":"#80C090"}],"spacing":[4,8,12],"feedback":0,"settle":0}"##
    static func envelope(_ revision: Int) -> String {
        let button = "{\"kind\":\"button\",\"label\":\"Submit\",\"symbol\":\"checkmark\",\"role\":\"prominent\",\"enabled\":\(revision == 1),\"event\":1}"
        let toggle = "{\"kind\":\"toggle\",\"label\":\"Option\",\"on\":\(revision >= 3),\"event\":0}"
        let detail = "{\"kind\":\"evidence\",\"label\":\"Receipt\",\"value\":\"Expanded detail\"}"
        let disclosure = "{\"kind\":\"disclosure\",\"title\":\"More\",\"expanded\":\(revision >= 4),\"event\":2,\"children\":[\(detail)]}"
        let node = "{\"kind\":\"screen\",\"title\":\"Native controls\",\"subtitle\":\"\",\"toolbar\":[],\"children\":[\(button),\(toggle),\(disclosure)]}"
        return "{\"version\":1,\"state\":\"s\(revision)\",\"slices\":[],\"patches\":[{\"key\":\"root\",\"revision\":\(revision),\"node\":\(node)}],\"removed\":[],\"requests\":[],\"diagnostics\":[],\"theme\":\(theme)}"
    }

}
