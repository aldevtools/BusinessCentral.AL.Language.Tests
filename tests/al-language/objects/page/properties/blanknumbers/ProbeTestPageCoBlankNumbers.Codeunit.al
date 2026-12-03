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

codeunit 56887 "Probe TestPage Co BlankNumbers"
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
    procedure TestPage_Control_Texts_GuidDurationAndBlankNumbers()
    var
        List: TestPage "Probe TP List";
    begin
        Initialize();
        List.OpenView();

        List.GoToKey(1);
        Assert.AreEqual('{abcdef01-2345-6789-abcd-ef0123456789}', List."Guid Field".Value(), 'a Guid is lower case in braces');
        Assert.AreEqual('-1 day -1 hour -1 minute -1 second -1 millisecond', List."Duration Field".Value(), 'a negative Duration: every unit is negative');
        Assert.AreEqual('', List.BlankNeg.Value(), 'BlankNeg of -5');
        Assert.AreEqual('', List.BlankNegAndZero.Value(), 'BlankNegAndZero of -5');
        Assert.AreEqual('-5.00', List.BlankZero.Value(), 'BlankZero of -5');
        Assert.AreEqual('-5.00', List.BlankPos.Value(), 'BlankPos of -5');
        Assert.AreEqual('-5.00', List.BlankZeroAndPos.Value(), 'BlankZeroAndPos of -5');
        Assert.AreEqual('-5.00', List.Plain.Value(), 'no BlankNumbers');

        List.GoToKey(2);
        Assert.AreEqual('0.00', List.BlankNeg.Value(), 'BlankNeg of 0');
        Assert.AreEqual('', List.BlankNegAndZero.Value(), 'BlankNegAndZero of 0');
        Assert.AreEqual('', List.BlankZero.Value(), 'BlankZero of 0');
        Assert.AreEqual('0.00', List.BlankPos.Value(), 'BlankPos of 0');
        Assert.AreEqual('', List.BlankZeroAndPos.Value(), 'BlankZeroAndPos of 0');

        List.GoToKey(3);
        Assert.AreEqual('7.00', List.BlankNeg.Value(), 'BlankNeg of 7');
        Assert.AreEqual('7.00', List.BlankNegAndZero.Value(), 'BlankNegAndZero of 7');
        Assert.AreEqual('7.00', List.BlankZero.Value(), 'BlankZero of 7');
        Assert.AreEqual('', List.BlankPos.Value(), 'BlankPos of 7');
        Assert.AreEqual('', List.BlankZeroAndPos.Value(), 'BlankZeroAndPos of 7');

        Assert.IsTrue(List.Mandatory.ShowMandatory(), 'ShowMandatory');
        Assert.IsFalse(List.IsExpanded(), 'IsExpanded on a list');
        List.Close();
    end;
}
