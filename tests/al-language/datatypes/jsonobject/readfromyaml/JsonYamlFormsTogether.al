// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-readfromyaml-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: YFN Yaml Support (codeunit 79894: tokens in a document, one read as Text and one as InStream)
// Area: what JsonObject.ReadFromYaml reads where two rare forms meet: an anchor, a tag, an alias, a null word, a question
//   mark, a colon, a flow collection as a key and a missing comma, next to each other. Each form has one test for the
//   documents that read and one for those that are no YAML. Each form alone: JsonYaml*.al.
//   Documents are written with the tokens of codeunit 79894: '~' line feed, '{~}' tilde.
// Not covered: a tag with a closing bracket at the start of a document, followed by a list, a scalar, a line feed or nothing
//   (!!x] [1]). Business Central ends the test there with an exception that [TryFunction] does not catch
//   (System.ArgumentException: Global tags must be valid URIs.).
// BC versions: 27, 28, 29

codeunit 77566 "JSON Yaml Forms Together"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Y: Codeunit "YFN Yaml Support";

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    // Src read as a Text and as an InStream gives the JSON text Json.
    local procedure Reads(Src: Text; Json: Text)
    begin
        Assert.AreEqual(Y.Doc(Json), Y.Both(Src, ''), Src);
    end;

    // Src is no YAML for both reads.
    local procedure Fails(Src: Text)
    begin
        Assert.AreEqual('FYamlBadFormat', Y.Both(Src, ''), Src);
    end;

    [Test]
    procedure ReadFromYaml_MissingComma_BesideAnchorTagAlias_Reads()
    // CLAIM: a plain or quoted scalar after a flow mapping entry needs no comma when the entry is an anchored or tagged quoted scalar, an anchored collection or an alias, or its value is an alias or an anchored value; after an anchored quoted value the scalar is lost, and after an anchored plain one it belongs to it.
    begin
        Initialize();

        Reads('{&x ''a'' b}', '{"a":null,"b":null}');
        Reads('{!!str ''a'' b}', '{"a":null,"b":null}');
        Reads('{&x [1] b}', '{"(Collection)":null,"b":null}');
        Reads('{&x {k: 1} b}', '{"(Collection)":null,"b":null}');
        Reads('{&x a b}', '{"a b":null}');
        Reads('{a: &x ''b'' c}', '{"a":"b"}');
        Reads('{a: &x [1] c}', '{"a":["1"],"c":null}');
        Reads('a: &x 1~b: {*x c}', '{"a":"1","b":{"1":null,"c":null}}');
        Reads('a: &x 1~b: {*x ''c''}', '{"a":"1","b":{"1":null,"c":null}}');
        Reads('a: &x 1~b: {c: *x d}', '{"a":"1","b":{"c":"1","d":null}}');
    end;

    [Test]
    procedure ReadFromYaml_MissingComma_BesideAnchorTagAlias_Fails()
    // CLAIM: an anchor, a tag or an alias directly after a flow entry, a scalar after a tagged quoted value, and a missing comma in a flow list beside an anchor, a tag or an alias are errors.
    begin
        Initialize();

        Fails('{''a'' &x b}');
        Fails('{[1] &x b}');
        Fails('{''a'' !!str b}');
        Fails('{a: !!str ''b'' c}');
        Fails('{a: ''b'' &x c}');
        Fails('{a: [1] &x c}');
        Fails('a: &x 1~b: {''c'' *x}');
        Fails('a: &x 1~b: {[1] *x}');
        Fails('a: &x 1~b: {c: [1] *x}');
        Fails('a: [&x ''b'' c]');
        Fails('a: [!!str ''b'' c]');
        Fails('a: &x 1~b: [*x c]');
        Fails('a: &x 1~b: [''c'' *x]');
    end;

    [Test]
    procedure ReadFromYaml_MissingComma_AfterQuestionKey_Reads()
    // CLAIM: a scalar after a quoted or collection key with a question mark is the value of that key, without a colon or a comma.
    begin
        Initialize();

        Reads('{? ''a'' b}', '{"a":"b"}');
        Reads('{? [1] b}', '{"(Collection)":"b"}');
        Reads('{? {k: 1} b}', '{"(Collection)":"b"}');
        Reads('{? a b}', '{"a b":null}');
        Reads('{? ''a'' ''b''}', '{"a":"b"}');
        Reads('{? ''a'', b}', '{"a":null,"b":null}');
        Reads('{? ''a'' : 1 b}', '{"a":"1 b"}');
    end;

    [Test]
    procedure ReadFromYaml_MissingComma_AfterQuestionKey_Fails()
    // CLAIM: a flow list or a pair after a quoted key with a question mark is an error without a comma.
    begin
        Initialize();

        Fails('{? ''a'' [1]}');
        Fails('{? ''a'' b: 1}');
    end;

    [Test]
    procedure ReadFromYaml_MissingComma_BeforePair_Reads()
    // CLAIM: a pair whose key is a scalar needs no comma after a flow collection that is the value of a mapping entry.
    begin
        Initialize();

        Reads('{a: [1] b: 2}', '{"a":["1"],"b":"2"}');
        Reads('{a: {k: 1} b: 2}', '{"a":{"k":"1"},"b":"2"}');
        Reads('{a: [1] ''b'': 2}', '{"a":["1"],"b":"2"}');
    end;

    [Test]
    procedure ReadFromYaml_MissingComma_BeforePair_Fails()
    // CLAIM: a pair after a quoted value, a collection key or a list item, and one that starts with a collection, a question mark or a colon, is an error without a comma.
    begin
        Initialize();

        Fails('{a: ''q'' b: 2}');
        Fails('{[1] b: 2}');
        Fails('{{k: 1} b: 2}');
        Fails('{a: [1] [b]: 2}');
        Fails('{a: [1] ? b: 2}');
        Fails('{a: [1] : 2}');
        Fails('a: [[1] b: 2]');
        Fails('a: [''q'' b: 2]');
    end;

    [Test]
    procedure ReadFromYaml_FlowMark_LaterPosition_Reads()
    // CLAIM: a question mark or colon without a blank after it starts a plain scalar in a list item, a later key and a collection key; the colon is dropped after a quoted or collection item.
    begin
        Initialize();

        Reads('{a: [?b]}', '{"a":["?b"]}');
        Reads('{a: [:b]}', '{"a":[":b"]}');
        Reads('{a: [1, ?b]}', '{"a":["1","?b"]}');
        Reads('{a: [1, :b]}', '{"a":["1",":b"]}');
        Reads('{a: ["q", :c]}', '{"a":["q","c"]}');
        Reads('{a: ["q", ?c]}', '{"a":["q","?c"]}');
        Reads('{a: 1, ?b: 1}', '{"a":"1","?b":"1"}');
        Reads('{a: 1, :b: 1}', '{"a":"1",":b":"1"}');
        Reads('{a: 1, ?b}', '{"a":"1","?b":null}');
        Reads('{a: 1, :b}', '{"a":"1",":b":null}');
        Reads('{? ?b}', '{"?b":null}');
        Reads('{? ?b: 1}', '{"?b":"1"}');
        Reads('{a: [[1], :b]}', '{"a":[["1"],"b"]}');
        Reads('{a: [[1], ?b]}', '{"a":[["1"],"?b"]}');
        Reads('{[1]: 1, :b: 1}', '{"(Collection)":"1",":b":"1"}');
        Reads('{a: [?b: 1]}', '{"a":[{"?b":"1"}]}');
        Reads('{a: [:b: 1]}', '{"a":[{":b":"1"}]}');
        Reads('{a: [?]}', '{"a":["?"]}');
        Reads('{a: [:]}', '{"a":[":"]}');
        Reads('{a: [??b]}', '{"a":["??b"]}');
        Reads('{a: [::b]}', '{"a":["::b"]}');
        Reads('[?b]: 1', '{"(Collection)":"1"}');
        Reads('[:b]: 1', '{"(Collection)":"1"}');
    end;

    [Test]
    procedure ReadFromYaml_FlowMark_LaterPosition_Fails()
    // CLAIM: a colon without a blank after a question mark that marks a key is an error.
    begin
        Initialize();

        Fails('{? :b}');
        Fails('{? :b: 1}');
    end;

    [Test]
    procedure ReadFromYaml_QuestionMark_InsideWord_Reads()
    // CLAIM: a question mark inside or at the end of a plain scalar belongs to it, with a blank on either side.
    begin
        Initialize();

        Reads('{a: b ? c}', '{"a":"b ? c"}');
        Reads('{a: b ?c}', '{"a":"b ?c"}');
        Reads('{a: b? c}', '{"a":"b? c"}');
        Reads('{a ? b: 1}', '{"a ? b":"1"}');
        Reads('{a ?b: 1}', '{"a ?b":"1"}');
        Reads('{a? b: 1}', '{"a? b":"1"}');
        Reads('{a: [b ? c]}', '{"a":["b ? c"]}');
        Reads('{a: [b ?c]}', '{"a":["b ?c"]}');
        Reads('{a: [b? c]}', '{"a":["b? c"]}');
        Reads('{a: b ?}', '{"a":"b ?"}');
        Reads('{a ?}', '{"a ?":null}');
        Reads('a: b ? c', '{"a":"b ? c"}');
        Reads('a ? b: 1', '{"a ? b":"1"}');
    end;

    [Test]
    procedure ReadFromYaml_QuestionMark_InsideWord_Fails()
    // CLAIM: a question mark after a quoted value, and a second pair after a plain value with a question mark, are errors.
    begin
        Initialize();

        Fails('{a: 1 ? b: 2}');
        Fails('{a: ''q'' ? b}');
        Fails('{a: ''q'' ?b}');
    end;

    [Test]
    procedure ReadFromYaml_ColonComma_AfterWord_Reads()
    // CLAIM: a word with a colon before a comma is a key without a value, before a closing bracket or brace the colon belongs to the word.
    begin
        Initialize();

        Reads('a: [b:,c]', '{"a":[{"b":null},"c"]}');
        Reads('a: [b:]', '{"a":["b:"]}');
        Reads('a: [b:, c]', '{"a":[{"b":null},"c"]}');
        Reads('a: [b: ,c]', '{"a":[{"b":null},"c"]}');
        Reads('a: [b:,c:,d]', '{"a":[{"b":null},{"c":null},"d"]}');
        Reads('a: [''b'':,c]', '{"a":[{"b":null},"c"]}');
        Reads('{a: [b:,c]}', '{"a":[{"b":null},"c"]}');
        Reads('{a: b:}', '{"a":"b:"}');
        Reads('{a:,b:,c: 1}', '{"a":null,"b":null,"c":"1"}');
        Reads('{a b:,c: 1}', '{"a b":null,"c":"1"}');
        Reads('a: [b c:,d]', '{"a":[{"b c":null},"d"]}');
    end;

    [Test]
    procedure ReadFromYaml_ColonComma_AfterWord_Fails()
    // CLAIM: a word with a colon before a comma is an error where it is the value of a flow mapping entry.
    begin
        Initialize();

        Fails('{a: b:,c: 1}');
    end;

    [Test]
    procedure ReadFromYaml_NullWordKey_WithoutColon_Reads()
    // CLAIM: a tilde that is an item of a flow list is null, with an anchor too.
    begin
        Initialize();

        Reads('{a: [{~}]}', '{"a":[null]}');
        Reads('{a: [&x {~}]}', '{"a":[null]}');
    end;

    [Test]
    procedure ReadFromYaml_NullWordKey_WithoutColon_Fails()
    // CLAIM: a null word as a key without a colon is an error, also with an anchor, a tag or a question mark.
    begin
        Initialize();

        Fails('{&x {~}}');
        Fails('{&x null}');
        Fails('{&x {~}, a: 1}');
        Fails('{&x null, a: 1}');
        Fails('{!!str {~}}');
        Fails('{!!null {~}}');
        Fails('? &x {~}');
        Fails('? &x null');
        Fails('{? {~}}');
        Fails('{? null}');
        Fails('{? &x {~}}');
        Fails('{? {~}, a: 1}');
        Fails('{a: [? {~}]}');
        Fails('{a: [? null]}');
        Fails('{a: [? &x {~}]}');
    end;

    [Test]
    procedure ReadFromYaml_NullWordKey_ByAlias_Reads()
    // CLAIM: an alias of a quoted tilde, of an empty quoted text and of a key that is a tilde is a key, and an alias of a tilde is null in a list.
    begin
        Initialize();

        Reads('a: &x ''{~}''~*x : 1', '{"a":"{~}","{~}":"1"}');
        Reads('a: &x {~}~b: [*x ]', '{"a":null,"b":[null]}');
        Reads('a: &x ''''~*x : 1', '{"a":"","":"1"}');
        Reads('&x {~} : 1~*x : 2', '{"{~}":"2"}');
    end;

    [Test]
    procedure ReadFromYaml_NullWordKey_ByAlias_Fails()
    // CLAIM: an alias of a null word or of an empty value is an error as a key, in a block mapping, a flow mapping and after a question mark.
    begin
        Initialize();

        Fails('a: &x {~}~*x : 1');
        Fails('a: &x null~*x : 1');
        Fails('a: &x Null~*x : 1');
        Fails('a: &x {~}~b: {*x : 1}');
        Fails('a: &x {~}~b: {*x }');
        Fails('a: &x {~}~? *x');
        Fails('a: &x {~}~? *x~: 1');
        Fails('a: &x~*x : 1');
        Fails('a: &x null~b: {? *x : 1}');
        Fails('a: &x null~b: {*x : 1, *x : 2}');
    end;

    [Test]
    procedure ReadFromYaml_FlowKey_ColonOnNextLine_Reads()
    // CLAIM: the colon of a flow mapping key may stand on the next line after a quoted key, and after an anchor with a quoted key behind a question mark.
    begin
        Initialize();

        Reads('{''a''~: 1}', '{"a":"1"}');
        Reads('{? ''a''~: 1}', '{"a":"1"}');
        Reads('{? &x ''a''~: 1}', '{"a":"1"}');
    end;

    [Test]
    procedure ReadFromYaml_FlowKey_ColonOnNextLine_Fails()
    // CLAIM: the colon of a flow key on the next line is an error after a plain key, an alias, a key with an anchor or a tag, and any key of a pair in a flow list; so is a key on the line after its anchor.
    begin
        Initialize();

        Fails('{&x ''a''~: 1}');
        Fails('{!!str ''a''~: 1}');
        Fails('{&x a~: 1}');
        Fails('{!!str a~: 1}');
        Fails('{&x [1]~: 1}');
        Fails('{a~: 1}');
        Fails('{? a~: 1}');
        Fails('a: &x b~c: {*x~: 1}');
        Fails('a: &x b~c: {*x ~: 1}');
        Fails('{&x~''a'': 1}');
        Fails('a: [&x ''a''~: 1]');
        Fails('a: [''a''~: 1]');
        Fails('{&x ''a''~:b}');
    end;

    [Test]
    procedure ReadFromYaml_OddKey_BesideAnchorTagAlias_Reads()
    // CLAIM: an empty key and a key with a question mark or a colon take a tagged value, an alias and an anchor without a value; a key with a question mark takes an anchor before it.
    begin
        Initialize();

        Reads('{: !!str 1}', '{"":"1"}');
        Reads('a: &x 1~b: {: *x}', '{"a":"1","b":{"":"1"}}');
        Reads('{a ? b: !!str 1}', '{"a ? b":"1"}');
        Reads('a: &x 1~b: {a?b: *x}', '{"a":"1","b":{"a?b":"1"}}');
        Reads('{:a: !!str 1}', '{":a":"1"}');
        Reads('a: &x 1~b: {:a: *x}', '{"a":"1","b":{":a":"1"}}');
        Reads('{&x ?a: 1}', '{"?a":"1"}');
        Reads('{&x a?b: 1}', '{"a?b":"1"}');
        Reads('{: &x}', '{"":null}');
        Reads('{:a: &x}', '{":a":null}');
    end;

    [Test]
    procedure ReadFromYaml_OddKey_BesideAnchorTagAlias_Fails()
    // CLAIM: an anchored value after an empty key or a key with a question mark or a colon is an error, as is an anchor or a tag before an empty key or one that starts with a colon.
    begin
        Initialize();

        Fails('{: &x 1}');
        Fails('{&x : 1}');
        Fails('{!!str : 1}');
        Fails('{a ? b: &x 1}');
        Fails('{a?b: &x 1}');
        Fails('{:a: &x 1}');
        Fails('{&x :a: 1}');
        Fails('{?a: &x 1}');
    end;

    [Test]
    procedure ReadFromYaml_BlockValue_StartsWithColon_Reads()
    // CLAIM: a block value that starts with a colon loses it after a collection key, and after a quoted key on the line after a flow collection whose last item is not quoted; after an empty list it keeps it.
    begin
        Initialize();

        Reads('"b": :x', '{"b":":x"}');
        Reads('b: :x', '{"b":":x"}');
        Reads('a: [1]~"b": :x', '{"a":["1"],"b":"x"}');
        Reads('a: []~"b": :x', '{"a":[],"b":":x"}');
        Reads('a: {k: 1}~"b": :x', '{"a":{"k":"1"},"b":"x"}');
        Reads('a: ["q"]~"b": :x', '{"a":["q"],"b":":x"}');
        Reads('a: [1]~''b'': :x', '{"a":["1"],"b":"x"}');
        Reads('a: [1]~"b": ::x', '{"a":["1"],"b":":x"}');
        Reads('a: [1]~c: 1~"b": :x', '{"a":["1"],"c":"1","b":":x"}');
        Reads('[1]: :x', '{"(Collection)":"x"}');
        Reads('{k: 1}: :x', '{"(Collection)":"x"}');
        Reads('[1]:  :x', '{"(Collection)":"x"}');
        Reads('a: [1]~[2]: :x', '{"a":["1"],"(Collection)":"x"}');
    end;

    [Test]
    procedure ReadFromYaml_BlockValue_StartsWithColon_Fails()
    // CLAIM: a list item with such a value after a mapping entry is an error.
    begin
        Initialize();

        Fails('a: [1]~- "b": :x');
    end;

    [Test]
    procedure ReadFromYaml_CollectionKey_WithTaggedMember_Reads()
    // CLAIM: a flow collection with a tagged, anchored, null or date member, or none, is the key (Collection).
    begin
        Initialize();

        Reads('{[!!timestamp 2020-01-01]: 1}', '{"(Collection)":"1"}');
        Reads('{[!!str 1]: 1}', '{"(Collection)":"1"}');
        Reads('{[!!int 1]: 1}', '{"(Collection)":"1"}');
        Reads('{[!!bool true]: 1}', '{"(Collection)":"1"}');
        Reads('{[&x 1]: 1}', '{"(Collection)":"1"}');
        Reads('{[{~}]: 1}', '{"(Collection)":"1"}');
        Reads('{[2020-01-01]: 1}', '{"(Collection)":"1"}');
        Reads('{{a: !!timestamp 2020-01-01}: 1}', '{"(Collection)":"1"}');
        Reads('{{a: {~}}: 1}', '{"(Collection)":"1"}');
        Reads('{[!!float 1.5]: 1}', '{"(Collection)":"1"}');
        Reads('{[]: 1}', '{"(Collection)":"1"}');
        Reads('{{}: 1}', '{"(Collection)":"1"}');
        Reads('? [!!timestamp 2020-01-01]~: 1', '{"(Collection)":"1"}');
    end;

    [Test]
    procedure ReadFromYaml_CollectionKey_WithTaggedMember_Fails()
    // CLAIM: a member that its !!int tag does not fit is an error inside a collection key too.
    begin
        Initialize();

        Fails('{[!!int x]: 1}');
    end;

    [Test]
    procedure ReadFromYaml_TagWithBracket_BeforeText_Fails()
    // CLAIM: a tag with a closing bracket is an error on a value, as a verbatim tag and before a mapping on the same line; an open list after the tag does not change the error.
    begin
        Initialize();

        Fails('!!x] a: 1');
        Fails('!!x] a: [');
        Fails('!<!x]> a: 1');
        Fails('!<!x]>~a: 1');
        Fails('!<!x]> [1]');
        Fails('a: !!x] 1');
        Fails('a: !!x] [');
        Fails('{a: !!x] 1}');
        Fails('a: [!!x] 1]');
    end;
}
