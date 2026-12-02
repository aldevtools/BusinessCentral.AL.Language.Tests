// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-the-user-interface
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALTFixtureCleanup (60019), TP Field Visible Card (page),
//                ASK Card (60920), ASK Header (60915), ASK Line (60916), shared Assert (60021);
//                self-contained page 68165 and codeunit 68164; its own log codeunit 68166 "Probe TestPage Log"
// Probe: written against a real BC 27.5 service tier (en-US, UTC); every literal below is what that
// tier produced. Other BC versions were not measured.
//
// Pins what a TestPage shows and raises: the text of a Guid, a negative Duration and a Decimal with
// each BlankNumbers value, the number of rows a list reads when it opens, that SetValue of the value a
// field already holds still runs OnValidate, what OnInsertRecord gets as BelowxRec for a row added with
// New(), and the full texts and codes of the TestPage errors (field or part not on the page, key
// arity, row not found, GetValidationError with index 0).
// BC versions: 27.5

codeunit 56890 "Probe TestPage Contrac GoToKey"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        PageLog: Codeunit "Probe TestPage Log";

    local procedure Initialize()
    var
        ALTUniversal: Record "ALT Universal";
        EntryNo: Integer;
    begin
        Cleanup.Initialize();
        for EntryNo := 1 to 60 do begin
            ALTUniversal.Init();
            ALTUniversal."Entry No." := EntryNo;
            ALTUniversal."Text Field" := 'row' + Format(EntryNo);
            ALTUniversal."Amount Field" := EntryNo;
            case EntryNo of
                1:
                    begin
                        ALTUniversal."Decimal Field" := -5;
                        ALTUniversal."Duration Field" := -90061001;
                        Evaluate(ALTUniversal."Guid Field", '{ABCDEF01-2345-6789-ABCD-EF0123456789}');
                    end;
                2:
                    ALTUniversal."Decimal Field" := 0;
                3:
                    ALTUniversal."Decimal Field" := 7;
            end;
            ALTUniversal.Insert();
        end;
        Commit();
        PageLog.Take();
    end;

    [Test]
    procedure TestPart_GoToKey_Arity_AndMissingKey()
    var
        Card: TestPage "ASK Card";
        Header: Record "ASK Header";
        Line: Record "ASK Line";
        Found: Boolean;
    begin
        Initialize();
        Line.DeleteAll();
        Header.DeleteAll();
        Header.Init();
        Header."No." := 'H1';
        Header.Insert();
        Line.Init();
        Line."No." := 'H1';
        Line."Line No." := 10000;
        Line.Insert();
        Commit();
        Card.OpenEdit();
        Card.GoToKey('H1');

        asserterror Card.Lines.GoToKey('H1');
        Assert.AreEqual('The number of arguments does not match the number of primary key fields.', GetLastErrorText(), 'arity');
        Assert.AreEqual('TestInvalidNumberOfKeyFieldValues', GetLastErrorCode(), 'arity code');

        Found := Card.Lines.GoToKey('H1', 99999);
        Assert.IsFalse(Found, 'a missing key with the result used');

        asserterror Card.Lines.GoToKey('H1', 99999);
        Assert.AreEqual('The row does not exist on the TestPage.', GetLastErrorText(), 'a missing key with the result discarded');
        Assert.AreEqual('TestRowNotFound', GetLastErrorCode(), 'code');
        Card.Close();
    end;
}
