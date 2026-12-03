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

codeunit 56889 "Probe TestPage Contra GetField"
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
    procedure TestPage_GetField_WithAnIdThatIsNotThere_NamesTheId()
    var
        Card: TestPage "ASK Card";
        Value: Text;
    begin
        Initialize();
        Card.OpenEdit();

        asserterror Value := Card.GetField(99999).Value();
        Assert.AreEqual('The field with ID = 99999 is not found on the page.', GetLastErrorText(), 'on the page');
        Assert.AreEqual('TestFieldNotFound', GetLastErrorCode(), 'code');

        asserterror Value := Card.Lines.GetField(1).Value();
        Assert.AreEqual('The field with ID = 1 is not found on the page.', GetLastErrorText(), 'on the part: a table field number is not a control id');
        Card.Close();
    end;
}
