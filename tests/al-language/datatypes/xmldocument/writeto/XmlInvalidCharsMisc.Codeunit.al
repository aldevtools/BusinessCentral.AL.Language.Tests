// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: a Text with character 0 assigned is 2 characters long ("xy": the character is dropped) and writes without error; XmlElement.Add(Text), XmlAttribute.Value and XmlText.Value set to a text with U+0001 make WriteTo raise Argument (TAB writes); a failed WriteTo(Text) leaves the Text variable unchanged; a clean subtree of the same document writes, and the document writes after the bad node is removed.
// BC versions: 27.5, 28.5, 29.0

codeunit 96924 "Xml Invalid Chars Misc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "Xml Invalid Chars Helper";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryDocText(Doc: XmlDocument; var Result: Text)
    begin
        Doc.WriteTo(Result);
    end;

    [TryFunction]
    local procedure TryElemText(El: XmlElement; var Result: Text)
    begin
        El.WriteTo(Result);
    end;

    [TryFunction]
    local procedure TryOther(Form: Integer; Value: Text; var Doc: XmlDocument)
    var
        Root: XmlElement;
        Attr: XmlAttribute;
        Txt: XmlText;
    begin
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('a');
        case Form of
            1:
                Root.Add(Value);
            2:
                begin
                    Attr := XmlAttribute.Create('b', 'z');
                    Root.Add(Attr);
                    Attr.Value(Value);
                end;
            3:
                begin
                    Txt := XmlText.Create('z');
                    Root.Add(Txt);
                    Txt.Value(Value);
                end;
        end;
        Doc.Add(Root);
    end;

    local procedure Other(Form: Integer; Code: Integer): Text
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        ClearLastError();
        if not TryOther(Form, 'x' + Helper.Ch(Code) + 'y', Doc) then
            exit('build code=' + GetLastErrorCode() + ' text=' + Helper.Esc(GetLastErrorText()));
        if not TryDocText(Doc, Result) then
            exit('write code=' + GetLastErrorCode() + ' text=' + Helper.Esc(GetLastErrorText()));
        exit('ok ' + Helper.Esc(Result));
    end;

    [Test]
    procedure Char0_InText()
    begin
        Observer.Observe('strlen', Format(StrLen('x' + Helper.Ch(0) + 'y')));
        Observer.Observe('elemtext', Helper.Cell(1, 0, 1));
        Observer.Observe('attrvalue', Helper.Cell(3, 0, 1));
        Observer.Expect('strlen', '2');
        Observer.Expect('elemtext', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>xy</a>');
        Observer.Expect('attrvalue', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="xy" />');
        Observer.Verify();
    end;

    [Test]
    procedure OtherSetters_Char1()
    begin
        Observer.Observe('elem_add_text', Other(1, 1));
        Observer.Observe('attr_value_setter', Other(2, 1));
        Observer.Observe('text_value_setter', Other(3, 1));
        Observer.Observe('elem_add_text_tab', Other(1, 9));
        Observer.Observe('attr_value_setter_tab', Other(2, 9));
        Observer.Observe('text_value_setter_tab', Other(3, 9));
        Observer.Expect('elem_add_text', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('attr_value_setter', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('text_value_setter', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('elem_add_text_tab', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('attr_value_setter_tab', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#x9;y" />');
        Observer.Expect('text_value_setter_tab', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure FailedWrite_TargetText()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Result: Text;
    begin
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('a', '', 'x' + Helper.Ch(1) + 'y');
        Doc.Add(Root);
        Result := 'before';
        Observer.Observe('doc_ok', Format(TryDocText(Doc, Result)));
        Observer.Observe('doc_result', Result);
        Result := 'before';
        Observer.Observe('elem_ok', Format(TryElemText(Root, Result)));
        Observer.Observe('elem_result', Result);
        Observer.Expect('doc_ok', 'No');
        Observer.Expect('doc_result', 'before');
        Observer.Expect('elem_ok', 'No');
        Observer.Expect('elem_result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure CleanSibling_WritesWhenBadNodeIsElsewhere()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Bad: XmlElement;
        Clean: XmlElement;
        Result: Text;
    begin
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('a');
        Bad := XmlElement.Create('b', '', 'x' + Helper.Ch(1) + 'y');
        Clean := XmlElement.Create('c', '', 'ok');
        Root.Add(Bad);
        Root.Add(Clean);
        Doc.Add(Root);
        Observer.Observe('clean_ok', Format(TryElemText(Clean, Result)));
        Observer.Observe('clean_result', Result);
        Observer.Observe('root_ok', Format(TryElemText(Root, Result)));
        Observer.ObserveError('root');
        Bad.Remove();
        Result := '';
        Observer.Observe('after_remove_ok', Format(TryDocText(Doc, Result)));
        Observer.Observe('after_remove_result', Helper.Esc(Result));
        Observer.Expect('clean_ok', 'Yes');
        Observer.Expect('clean_result', '<c>ok</c>');
        Observer.Expect('root_ok', 'No');
        Observer.Expect('root|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('root|code', 'Argument');
        Observer.Expect('after_remove_ok', 'Yes');
        Observer.Expect('after_remove_result', '<?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <c>ok</c>\u000D\u000A</a>');
        Observer.Verify();
    end;
}
