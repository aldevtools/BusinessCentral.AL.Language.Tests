// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-readfromyaml-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: YFN Yaml Support (codeunit 79894: tokens in a document, one read as Text and one as InStream)
// Area: which character sequences JsonObject.ReadFromYaml reads as keys, values, comments, markers or an error. One test
//   per rule; each holds the forms on both sides of it, in block and flow collections. The rules came from about
//   1.6 million generated texts, of which 5,724 were read on Business Central.
//   Documents are written with the tokens of codeunit 79894: '~' line feed, '{T}' tab, '{~}' tilde.
// Not covered: tags beyond !!str, anchor names, %TAG, characters outside ASCII, depth (JsonYamlFinal*.al, JsonYamlRemaining.al).
// Also no test: a text that starts with ... and goes on after it. Business Central ends the test there with an exception
//   that asserterror and [TryFunction] do not catch (System.InvalidOperationException: The scanner should contain no more tokens.).
// BC versions: 27, 28, 29

codeunit 77482 "JSON Yaml Reader Rules"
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

    // Src is YAML, but no mapping.
    local procedure NoObject(Src: Text)
    begin
        Assert.IsTrue(Y.Both(Src, '').StartsWith('FInvalidJsonType'), Src);
    end;

    [Test]
    procedure ReadFromYaml_FlowPlain_FirstCharacter()
    // CLAIM: where a flow key or list item may start, any character that is no flow indicator starts a plain scalar; | > % @ and a backquote do not after a key.
    begin
        Initialize();

        Fails('{a: |}');
        Fails('{a: >b}');
        Reads('{|a: 1}', '{"|a":"1"}');
        Reads('{%a: 1}', '{"%a":"1"}');
        Reads('{@a: 1}', '{"@a":"1"}');
        Reads('{`a: 1}', '{"`a":"1"}');
        Reads('{a: ?b}', '{"a":"?b"}');
        Reads('{?a: 1}', '{"?a":"1"}');
        Reads('{:a: 1}', '{":a":"1"}');
        Reads('{a: :b}', '{"a":":b"}');
        Reads('{a: b?c}', '{"a":"b?c"}');
        Reads('{a: b?}', '{"a":"b?"}');
        Reads('{a: [|, >, %]}', '{"a":["|",">","%"]}');
        Fails('{a: |}~b: 1');
        Fails('{a: &x |}');
        Fails('{a: "b"|}');
        Fails('a: |b');
        Fails('a: @b');
        Fails('a: `b');
        Fails('a: %b');
    end;

    [Test]
    procedure ReadFromYaml_FlowDash_Alone()
    // CLAIM: a dash before a flow indicator is an error, before any other character it starts a plain scalar.
    begin
        Initialize();

        Fails('{a: [-]}');
        Fails('{a: [-,1]}');
        Fails('{a: -}');
        Reads('{a: [--]}', '{"a":["--"]}');
        Reads('{a: [-1, -b]}', '{"a":["-1","-b"]}');
        Fails('{a: [- 1]}');
        Reads('{-: 1}', '{"-":"1"}');
        Fails('{a: [-[1]]}');
        Fails('{-}');
        Fails('{ - }');
        Fails('{- : 1}');
    end;

    [Test]
    procedure ReadFromYaml_FlowColon_WithoutBlank()
    // CLAIM: a colon with no blank after it ends a key only after a quoted scalar or a flow collection.
    begin
        Initialize();

        Reads('{"a":1}', '{"a":"1"}');
        Reads('{''a'':b}', '{"a":"b"}');
        Reads('{"a"::b}', '{"a":":b"}');
        Reads('{a:b}', '{"a:b":null}');
        Reads('{a:b: 1}', '{"a:b":"1"}');
        Reads('{a:,b: 1}', '{"a":null,"b":"1"}');
        Reads('{a: 1, "b":c, d:e}', '{"a":"1","b":"c","d:e":null}');
        Reads('{[1]:b}', '{"(Collection)":"b"}');
        Reads('{{a: 1}:b}', '{"(Collection)":"b"}');
        Reads('{"a" :b}', '{"a":"b"}');
        Reads('{"a":[1]}', '{"a":["1"]}');
        Fails('{a:[1]}');
        Reads('{a:"b"}', '{"a:\"b\"":null}');
        Reads('{"a":}', '{"a":null}');
        Reads('{a:}', '{"a:":null}');
        Reads('{a: [b:c, "d":e]}', '{"a":["b:c",{"d":"e"}]}');
        Fails('{a: {},:  "b": 1}');
        Fails('{a: {}, "b": :c}');
        Reads('{a: "q", b: :c}', '{"a":"q","b":":c"}');
        Reads('[1]: :c', '{"(Collection)":"c"}');
    end;

    [Test]
    procedure ReadFromYaml_FlowColon_EmptyKey()
    // CLAIM: a colon where a flow key may start is an empty key.
    begin
        Initialize();

        Reads('{: 1}', '{"":"1"}');
        Reads('{:}', '{":":null}');
        Reads('{: }', '{"":null}');
        Reads('{:,a: 1}', '{"":null,"a":"1"}');
        Reads('{: {~}}', '{"":null}');
        Reads('{a: [: 1]}', '{"a":[{"":"1"}]}');
        Reads('{a: 1, : 2}', '{"a":"1","":"2"}');
        Reads('{ : [1]}', '{"":["1"]}');
        Fails(': 1');
    end;

    [Test]
    procedure ReadFromYaml_FlowMapping_MissingComma()
    // CLAIM: a scalar after a key without a colon is its value, and a scalar may follow a collection without a comma.
    begin
        Initialize();

        Reads('{''y'' a}', '{"y":"a"}');
        Reads('{''y''a, b}', '{"y":"a","b":null}');
        Reads('{"y""z"}', '{"y":"z"}');
        Reads('{''y''~z}', '{"y":"z"}');
        Fails('{''y'' z: 1}');
        Reads('{[1] b}', '{"(Collection)":null,"b":null}');
        Reads('{a: [1] b}', '{"a":["1"],"b":null}');
        Fails('{a: ''b'' ''c''}');
        Reads('{''a'' ''b'' ''c''}', '{"a":"b","c":null}');
        Fails('{''a'': 1 ''b'': 2}');
        Fails('{a: [''b'' c]}');
        Fails('{a: {b: 1} {c: 2}}');
        Fails('{[1] [2]}');
        Reads('{? a ''b''}', '{"a ''b''":null}');
        Reads('{''a'' {~}}', '{"a":null}');
    end;

    [Test]
    procedure ReadFromYaml_NullWord_AsKey()
    // CLAIM: a null word is a key when the parser sees the colon after it in time, and an error otherwise.
    begin
        Initialize();

        Fails('? {~}');
        Reads('? {~}~: 1', '{"{~}":"1"}');
        Reads('? null~: 1', '{"null":"1"}');
        Fails('? null');
        Reads('? ''{~}''', '{"{~}":null}');
        Fails('{{~}}');
        Reads('{{~}: 1}', '{"{~}":"1"}');
        Fails('{null}');
        Fails('{null, a: 1}');
        Reads('{? {~} : 1}', '{"{~}":"1"}');
        Fails('a: {? null : 1}');
        Reads('a: {? b : 1}', '{"a":{"b":"1"}}');
        Reads('null: 1', '{"null":"1"}');
        Reads('{~}:', '{"{~}":null}');
        Fails('? {{~}}~: 1');
        Reads('? {{~}: 1}~: 1', '{"(Collection)":"1"}');
        Reads('? - {~}~: 1', '{"(Collection)":"1"}');
        Fails('? !!str {~}');
        Reads('? !!str {~}~: 1', '{"{~}":"1"}');
        Reads('? !!str a', '{"a":null}');
        Reads('&x {~}: 1~b: *x', '{"{~}":"1","b":"{~}"}');
    end;

    [Test]
    procedure ReadFromYaml_Comment_WithoutBlank()
    // CLAIM: a # right after a double-quoted scalar, a ], a flow comma or a block scalar header is an error.
    begin
        Initialize();

        Fails('a: "x"#c');
        Reads('a: "x" #c', '{"a":"x"}');
        Reads('a: ''x''#c', '{"a":"x"}');
        Reads('a: ''x'' #c', '{"a":"x"}');
        Fails('a: [1]#c');
        Reads('a: [1] #c', '{"a":["1"]}');
        Reads('a: {b: 1}#c', '{"a":{"b":"1"}}');
        Fails('a: [1,#c~ 2]');
        Reads('a: [1, #c~ 2]', '{"a":["1","2"]}');
        Reads('a: [1 #c~ ,2]', '{"a":["1","2"]}');
        Reads('a: [#c~ 1]', '{"a":["1"]}');
        Fails('a: |#c~ x');
        Reads('a: | #c~ x', '{"a":"x"}');
        Fails('a: >#c~ x');
        Fails('a: |-#c~ x');
        Reads('a: x#c', '{"a":"x#c"}');
        Fails('a: *b#c');
        Reads('a: 1~#c', '{"a":"1"}');
    end;

    [Test]
    procedure ReadFromYaml_Comment_BetweenPlainScalars()
    // CLAIM: a plain scalar does not go on after a comment, and no second scalar follows it there. A new key or a comma between the two makes the text readable.
    begin
        Initialize();

        Fails('a #c~b: 1');
        Fails('a~#c~b: 1');
        Fails('a #c~''b'': 1');
        Reads('a: 1 #c~b: 2', '{"a":"1","b":"2"}');
        Reads('a: 1~#c~b: 2', '{"a":"1","b":"2"}');
        Fails('a: x #c~  y');
        Fails('a: x~  #c~  y');
        NoObject('- a #c~- b');
        Fails('a: [x #c~ y]');
        Reads('a: [x, #c~ y]', '{"a":["x","y"]}');
    end;

    [Test]
    procedure ReadFromYaml_PlainKey_OverLines()
    // CLAIM: a plain or quoted scalar over several lines is no key in block form without `?`. In a flow mapping and after `?` it is one.
    begin
        Initialize();

        Fails('a~b: 1');
        Fails('a~ b: 1');
        Fails('k: a~  b: 1');
        Fails('''a~ b'': 1');
        Fails('"a~ b": 1');
        Reads('{a~ b: 1}', '{"a b":"1"}');
        Reads('{''a~ b'': 1}', '{"a b":"1"}');
        Reads('? a~ b~: 1', '{"a b":"1"}');
    end;

    [Test]
    procedure ReadFromYaml_PlainValue_WithColon()
    // CLAIM: a colon and a blank in a plain value on the line of its key is an error.
    begin
        Initialize();

        Fails('a: b: c');
        Fails('a: b:');
        Fails('a: ''b'': c');
        Fails('a: "b": c');
        Fails('- a: b: c');
        Reads('a: b :c', '{"a":"b :c"}');
        Reads('a: b:c', '{"a":"b:c"}');
        Reads('a: x *b: c', '{"a":"x *b: c"}');
        Fails('a: [1]: 2');
        Fails('a: &x b: c');
        Fails('a: !!str b: c');
    end;

    [Test]
    procedure ReadFromYaml_BlockPlain_FirstCharacter()
    // CLAIM: in a block, ? : and - start a plain scalar before a character that is no blank.
    begin
        Initialize();

        Reads('?a: 1', '{"?a":"1"}');
        Reads(':a: 1', '{":a":"1"}');
        Reads('-a: 1', '{"-a":"1"}');
        Reads('a: ?b', '{"a":"?b"}');
        Reads('a: :b', '{"a":":b"}');
        Reads('a: -b', '{"a":"-b"}');
        Fails('a: ?');
        Fails('a: :');
        Fails('a: -');
        Reads('a:~- ?b~- :c~- -d', '{"a":["?b",":c","-d"]}');
        Reads('a: ["q"]~b: :x', '{"a":["q"],"b":":x"}');
        Reads('a: "q"~b: :x', '{"a":"q","b":":x"}');
        Reads('a: [1]~b: :x', '{"a":["1"],"b":":x"}');
        Reads('a: [1]~b: c~d: :x', '{"a":["1"],"b":"c","d":":x"}');
        Reads('a: ::b', '{"a":"::b"}');
        Reads('a: [q]~b: ::x', '{"a":["q"],"b":"::x"}');
    end;

    [Test]
    procedure ReadFromYaml_Quoted_LineIndentation()
    // CLAIM: a later line of a double-quoted scalar must be indented past the open block, of a single-quoted one not.
    begin
        Initialize();

        Fails('a: "x~y"');
        Reads('a: "x~ y"', '{"a":"x y"}');
        Reads('a: ''x~y''', '{"a":"x y"}');
        Reads('a: ''x~ y''', '{"a":"x y"}');
        Reads('a: "x~~ y"', '{"a":"x\ny"}');
        Fails('a: "x~~y"');
        Fails('a:~  b: "x~  y"');
        Reads('a:~  b: ''x~  y''', '{"a":{"b":"x y"}}');
        Reads('a:~  b: "x~   y"', '{"a":{"b":"x y"}}');
        Reads('a:~  b: ''x~y''', '{"a":{"b":"x y"}}');
        Fails('a:~- "x~y"');
        Reads('a:~- ''x~y''', '{"a":["x y"]}');
        Reads('a:~- "x~ y"', '{"a":["x y"]}');
        Reads('{a: "x~y"}', '{"a":"x y"}');
        Fails('a: {b: "x~y"}');
        Reads('a: {b: ''x~y''}', '{"a":{"b":"x y"}}');
        Reads('a: ["x~ y"]', '{"a":["x y"]}');
    end;

    [Test]
    procedure ReadFromYaml_FlowPlain_LineIndentation()
    // CLAIM: a later line of a plain scalar in a flow form must be indented past the open block.
    begin
        Initialize();

        Fails('a: [x~y]');
        Reads('a: [x~ y]', '{"a":["x y"]}');
        Fails('a: [x,~y]');
        Fails('a: [~x]');
        Reads('a: [x~]', '{"a":["x"]}');
        Reads('{a: x~y}', '{"a":"x y"}');
        Reads('{a: x~ y}', '{"a":"x y"}');
        Fails('a:~  b: [x~  y]');
        Reads('a:~  b: [x~   y]', '{"a":{"b":["x y"]}}');
        Fails('a:~  b: {c: x~ y}');
        Fails('a:~  b: {c: x,~ d: y}');
        Fails('a: {b~: 1}');
    end;

    [Test]
    procedure ReadFromYaml_Directive_Names()
    // CLAIM: a directive needs a name of word characters before a blank; an unknown one is skipped.
    begin
        Initialize();

        Fails('%~---~a: 1');
        Reads('%A~---~a: 1', '{"a":"1"}');
        Reads('%A b c~---~a: 1', '{"a":"1"}');
        Reads('%A #c~---~a: 1', '{"a":"1"}');
        Fails('%A');
        Fails('%A.b~---~a: 1');
        Reads('%-A~---~a: 1', '{"a":"1"}');
        Fails('% A~---~a: 1');
        Reads('%YAML 1.2~---~a: 1', '{"a":"1"}');
        Fails('%YAML 1.2');
        Reads('%A b~a: 1', '{"a":"1"}');
        Fails('a: 1~%A');
        Fails('a: 1~%A~---~b: 1');
        Fails('a: 1~...~%A~---~b: 1');
        Fails(' %A: 1');
    end;

    [Test]
    procedure ReadFromYaml_BlockScalar_AsKey()
    // CLAIM: after an empty block scalar the next line at its column must be a key.
    begin
        Initialize();

        Fails('a: |~b');
        Reads('a: |~b: 1', '{"a":"","b":"1"}');
        Fails('a: >~b');
        Fails('a: |~ x~b');
        Reads('a: |~ x~b: 1', '{"a":"x\n","b":"1"}');
        Fails('a: |~- b');
        Fails('a:~  b: |~  c');
        Reads('a:~  b: |~  c: 1', '{"a":{"b":"","c":"1"}}');
        Reads('a:~- |~- b', '{"a":["","b"]}');
        Fails('- |~b: 1');
    end;

    [Test]
    procedure ReadFromYaml_BlockScalar_FirstLineIndentation()
    // CLAIM: the empty lines above the first line of a block scalar may not hold more spaces than it.
    begin
        Initialize();

        Fails('a: |~   ~ x');
        Fails('a: |~  ~ x');
        Reads('a: |~ ~ x', '{"a":"\nx"}');
        Reads('a: |~~ x', '{"a":"\nx"}');
        Fails('a: |~    ~  x');
        Fails('a: |~   ~  x');
        Fails('a: >~   ~ x');
        Fails('a: >~  ~ x');
        Reads('a: >~ ~ x', '{"a":"\nx"}');
        Reads('a: >~~ x', '{"a":"\nx"}');
        Reads('a: |~ x~   ~ y', '{"a":"x\n  \ny"}');
        Reads('a: >~ x~   ~ y', '{"a":"x\n  \ny"}');
        Reads('a: |2~   ~  x', '{"a":" \nx"}');
        Fails('a: |~   ~b: 1');
        Fails('a: >~   ~b: 1');
        Reads('a: |~   ', '{"a":""}');
        Fails('a: |~  ~');
        Reads('a: |~ ~', '{"a":""}');
        Fails('a: >~  ~');
        Fails('a: >~ ~');
        Fails('a: |-~   ~');
    end;

    [Test]
    procedure ReadFromYaml_BlockScalar_Tab()
    // CLAIM: a tab at the start of a line of a block scalar is text.
    begin
        Initialize();

        Fails('a: |~{T}x');
        Reads('a: |~ {T}x', '{"a":"\tx"}');
        Fails('a: |~ x~{T}y');
        Reads('a: |~ x~ {T}y', '{"a":"x\n\ty"}');
        Reads('a: >~ {T}x', '{"a":"\tx"}');
        Fails('a: >~{T}x');
        Fails('a: |~{T}~ x');
        Fails('a: |1~{T}x');
        Fails('a: |~  x~ {T}y');
    end;

    [Test]
    procedure ReadFromYaml_BlockScalar_DocumentLevel()
    // CLAIM: a block scalar that is the document ends at a document marker and may start at column 0.
    begin
        Initialize();

        NoObject('|~x');
        NoObject('--- |~x~...');
        NoObject('--- |~ x~...~');
        Fails('|~ x~---~a: 1');
        NoObject('>~x~y');
        Fails('|~ x~y');
        Reads('a: |~ x~...', '{"a":"x\n"}');
        Fails('a: |~ x~...~b: 1');
        Reads('a: |~ ...', '{"a":"..."}');
        Reads('a: |~...', '{"a":""}');
        NoObject('- |~ x~...~');
        NoObject('|~...');
        Fails('|~...~b: 1');
        Fails('a: |~...b');
    end;

    [Test]
    procedure ReadFromYaml_Tab_BeforeNode()
    // CLAIM: a tab before a block node is white space only past the indentation of the open block.
    begin
        Initialize();

        Reads('{T}a: 1', '{"a":"1"}');
        Fails('a: 1~{T}b: 2');
        Fails('a:~{T}b: 1');
        Fails('a:~{T}- 1');
        Reads('a:~ {T}b: 1', '{"a":{"b":"1"}}');
        Fails('a:~  b: 1~ {T}c: 2');
        Fails('a:~  b: 1~  {T}c: 2');
        Fails('a: 1~ {T}b: 2');
        Reads('a:~- {T}b: 1', '{"a":[{"b":"1"}]}');
        Reads('a:~-{T}b', '{"a":["b"]}');
        Reads('a:{T}b', '{"a":"b"}');
        Reads('a: {T} b', '{"a":"b"}');
        Fails('a: 1~{T}');
        Fails('a: 1~{T}#c');
        Fails('a: 1~{T}~b: 2');
        Fails('a:~- 1~{T}- 2');
        Fails('a:~{T}b');
        Reads('a: [~{T}1]', '{"a":["1"]}');
        Reads('a: [1,~{T}2]', '{"a":["1","2"]}');
        Fails('a: ~{T}');
        Fails('a:~{T}~b: 1');
        Fails('a: |~{T}~');
        Fails('-~{T}');
        Reads('a:~  {T}- b', '{"a":["b"]}');
        Reads('a:~- b~ {T}- c', '{"a":["b - c"]}');
    end;

    [Test]
    procedure ReadFromYaml_BlockColon_EmptyKey()
    // CLAIM: a colon without a key before it is an error, at column 0 and indented. An empty key needs quotes after `?`, and a colon after a `?` key is read.
    begin
        Initialize();

        Fails(': 1');
        Fails(':');
        Fails(': 1~b: 2');
        Fails('a: 1~: 2');
        Fails('a: 1~: 2~b: 3');
        Fails('a:~  b: 1~: 2');
        Fails(' : 1');
        Fails(': a: 1');
        Fails(':~  a: 1');
        Fails(':~- 1');
        Reads('? ''''~: 1', '{"":"1"}');
        Fails('? ~: 1');
        Fails('a:~  : 1');
        Fails('a:~- : 1');
        Fails(': 1~: 2');
        Fails(': - 1');
        Reads('? k~:', '{"k":null}');
        Reads('? k~: 1', '{"k":"1"}');
        Reads('? - k~: 1', '{"(Collection)":"1"}');
        Reads('? - k~:', '{"(Collection)":null}');
        Reads('a:~  ? - k~  : 1', '{"a":{"(Collection)":"1"}}');
    end;

    [Test]
    procedure ReadFromYaml_DocumentEnd_LineRest()
    // CLAIM: after ... only a comment may follow on its line, and it may stand more than once.
    begin
        Initialize();

        Reads('a: 1~...', '{"a":"1"}');
        Reads('a: 1~... #c', '{"a":"1"}');
        Fails('a: 1~...#c');
        Fails('a: 1~... b');
        Fails('a: 1~...b');
        Reads('a: 1~... {T}', '{"a":"1"}');
        Reads('a: 1~...~...', '{"a":"1"}');
        Reads('a: 1~...~...~...~', '{"a":"1"}');
        Fails('a: 1~...~b: 2');
        Fails('a: 1~...~---~b: 2');
        NoObject('---~...~...');
        NoObject('...');
        NoObject('...~');
        NoObject('... #c');
        Reads('a:~...', '{"a":null}');
        Reads('a: 1~ ...', '{"a":"1 ..."}');
        NoObject('--- ...~');
    end;

    [Test]
    procedure ReadFromYaml_Anchor_Position()
    // CLAIM: an anchor names the node after it on its line, not an entry of a block list.
    begin
        Initialize();

        Fails('a: &x - 1');
        Reads('a: &x~- 1~b: *x', '{"a":["1"],"b":["1"]}');
        Reads('&x a: 1~b: *x', '{"a":"1","b":"a"}');
        Reads('a: &x~  b: 1~c: *x', '{"a":{"b":"1"},"c":{"b":"1"}}');
        Reads('a: &x', '{"a":null}');
        Reads('a: &x~b: *x', '{"a":null,"b":null}');
        Reads('a: &x 1~b: [*x, *x]', '{"a":"1","b":["1","1"]}');
        Reads('a: &x 1~b: {c: *x}', '{"a":"1","b":{"c":"1"}}');
        Reads('a: &x 1~*x : 2', '{"a":"1","1":"2"}');
        Reads('a: &x k~? *x~: 2', '{"a":"k","k":"2"}');
        Fails('a: &x &y 1');
        Fails('a: *x');
    end;
}
