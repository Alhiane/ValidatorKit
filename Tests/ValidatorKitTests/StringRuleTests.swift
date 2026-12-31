import Foundation
import Testing
import ValidatorKit

@Suite("String rules")
struct StringRuleTests {
    @Test("Prefix, suffix and substring matches are case-sensitive and respect Unicode equivalence")
    func testStringMatching() {
        let value = "Cafe\u{301}👩🏽‍💻東京"
        #expect(PrefixRule(prefix: "Café").validate(value) == nil)
        #expect(PrefixRule(prefix: "café").validate(value) != nil)
        #expect(PrefixRule(prefix: "東京").validate(value) != nil)
        #expect(SuffixRule(suffix: "東京").validate(value) == nil)
        #expect(SuffixRule(suffix: "👩🏽‍💻").validate(value) != nil)
        #expect(ContainsRule(substring: "é👩🏽‍💻").validate(value) == nil)
        #expect(ContainsRule(substring: "CAFÉ").validate(value) != nil)
        #expect(ContainsRule(substring: ".*").validate(value) != nil)
    }

    @Test("Empty strings follow Swift string matching and set membership")
    func testEmptyStrings() {
        #expect(PrefixRule(prefix: "").validate("") == nil)
        #expect(SuffixRule(suffix: "").validate("abc") == nil)
        #expect(ContainsRule(substring: "").validate("abc") != nil)
        #expect(NoWhitespaceRule().validate("") == nil)
        let emptySet = CharacterSetRule(set: CharacterSet())
        #expect(emptySet.validate("") == nil)
        #expect(emptySet.validate("a") != nil)
    }

    @Test("Rejects Unicode whitespace anywhere", arguments: [" a", "a ", "a\tb", "\r\n", "a\u{A0}b", "\u{3000}", " \u{301}"])
    func testNoWhitespace(_ value: String) {
        #expect(NoWhitespaceRule().validate(value) != nil)
    }

    @Test("Character sets check every scalar of a grapheme")
    func testCharacterSet() {
        #expect(CharacterSetRule(set: .letters).validate("東京ع") == nil)
        #expect(CharacterSetRule(set: .letters).validate("abc1") != nil)
        let combined = "e\u{301}"
        #expect(CharacterSetRule(set: CharacterSet(charactersIn: "e")).validate(combined) != nil)
        #expect(CharacterSetRule(set: CharacterSet(charactersIn: combined)).validate(combined) == nil)
        #expect(CharacterSetRule(set: CharacterSet(charactersIn: "👩")).validate("👩🏽‍💻") != nil)
    }

    @Test("Nil and non-string inputs return each rule's message")
    func testInvalidInputs() {
        let matchingRules: [any ValidationRule] = [
            PrefixRule(prefix: "💯%"), SuffixRule(suffix: "💯%"), ContainsRule(substring: "💯%")
        ]
        for rule in matchingRules {
            #expect(rule.message.contains("💯%"))
        }
        for rule in matchingRules + [NoWhitespaceRule(), CharacterSetRule(set: .letters)] {
            #expect(!rule.message.isEmpty)
            #expect(rule.validate(nil)?.message == rule.message)
            #expect(rule.validate(42)?.message == rule.message)
        }
    }
}
