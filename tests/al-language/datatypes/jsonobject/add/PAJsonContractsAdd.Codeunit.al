// Observe-only probes (writer A). Rows: JSON WriteTo compact, ReadFrom wrong kind, Add copy/share, Path, ISO reads,
// typed getter errors, exponent floats, Duration/Time/DateTime values, YAML.
codeunit 56362 "PA Json Contracts Add"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Add_TokenWithParent_CopyOrShare()
    var
        O: Codeunit "Probe Observer";
        P1: JsonObject;
        P2: JsonObject;
        Child: JsonObject;
        Tok: JsonToken;
        Tok2: JsonToken;
        Txt: Text;
    begin
        // free (unattached) object added: shared?
        Child.Add('x', 1);
        P1.Add('c', Child);
        Child.Add('y', 2);
        P1.WriteTo(Txt);
        O.Observe('free_child_after_later_change_via_original', Txt);
        // token that already has a parent added elsewhere: copy?
        P1.Get('c', Tok);
        P2.Add('c', Tok);
        Tok.AsObject().Add('z', 3);
        P1.WriteTo(Txt);
        O.Observe('p1_after_change_via_token', Txt);
        P2.WriteTo(Txt);
        O.Observe('p2_after_change_via_token', Txt);
        P2.Get('c', Tok2);
        Tok2.AsObject().Add('w', 4);
        P1.WriteTo(Txt);
        O.Observe('p1_after_change_via_p2_token', Txt);
        P2.WriteTo(Txt);
        O.Observe('p2_after_change_via_p2_token', Txt);
        O.Expect('free_child_after_later_change_via_original', '{"c":{"x":1,"y":2}}');
        O.Expect('p1_after_change_via_token', '{"c":{"x":1,"y":2,"z":3}}');
        O.Expect('p2_after_change_via_token', '{"c":{"x":1,"y":2}}');
        O.Expect('p1_after_change_via_p2_token', '{"c":{"x":1,"y":2,"z":3}}');
        O.Expect('p2_after_change_via_p2_token', '{"c":{"x":1,"y":2,"w":4}}');
        O.Verify();
    end;

    [Test]
    procedure Add_ArrayElementWithParent_CopyOrShare()
    var
        O: Codeunit "Probe Observer";
        A1: JsonArray;
        A2: JsonArray;
        Child: JsonObject;
        Tok: JsonToken;
        Txt: Text;
    begin
        Child.Add('x', 1);
        A1.Add(Child);
        A1.Get(0, Tok);
        A2.Add(Tok);
        Tok.AsObject().Add('after', 2);
        A1.WriteTo(Txt);
        O.Observe('a1', Txt);
        A2.WriteTo(Txt);
        O.Observe('a2', Txt);
        Child.Add('late', 3);
        A1.WriteTo(Txt);
        O.Observe('a1_after_original_change', Txt);
        A2.WriteTo(Txt);
        O.Observe('a2_after_original_change', Txt);
        O.Expect('a1', '[{"x":1,"after":2}]');
        O.Expect('a2', '[{"x":1}]');
        O.Expect('a1_after_original_change', '[{"x":1,"after":2,"late":3}]');
        O.Expect('a2_after_original_change', '[{"x":1}]');
        O.Verify();
    end;
}
