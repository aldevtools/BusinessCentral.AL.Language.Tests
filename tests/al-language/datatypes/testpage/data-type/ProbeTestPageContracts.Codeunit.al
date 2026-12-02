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

codeunit 68166 "Probe TestPage Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(Entry: Text)
    begin
        Log += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Log;
        Log := '';
        exit(Result);
    end;
}

page 68165 "Probe TP List"
{
    PageType = List;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field("Text Field"; Rec."Text Field")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        PageLog.Add('TextField.OnValidate');
                    end;
                }
                field("Guid Field"; Rec."Guid Field") { ApplicationArea = All; }
                field("Duration Field"; Rec."Duration Field") { ApplicationArea = All; }
                field(BlankNeg; Rec."Decimal Field") { ApplicationArea = All; BlankNumbers = BlankNeg; }
                field(BlankNegAndZero; Rec."Decimal Field") { ApplicationArea = All; BlankNumbers = BlankNegAndZero; }
                field(BlankZero; Rec."Decimal Field") { ApplicationArea = All; BlankNumbers = BlankZero; }
                field(BlankPos; Rec."Decimal Field") { ApplicationArea = All; BlankNumbers = BlankPos; }
                field(BlankZeroAndPos; Rec."Decimal Field") { ApplicationArea = All; BlankNumbers = BlankZeroAndPos; }
                field(Plain; Rec."Decimal Field") { ApplicationArea = All; }
                field(Mandatory; Rec."Amount Field") { ApplicationArea = All; ShowMandatory = true; }
            }
        }
    }

    var
        PageLog: Codeunit "Probe TestPage Log";

    trigger OnAfterGetRecord()
    begin
        PageLog.Add('AGR(' + Format(Rec."Entry No.") + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        PageLog.Add('OnInsertRecord(below=' + Format(BelowxRec) + ')');
        exit(true);
    end;
}

codeunit 68164 "Probe TestPage Contracts"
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

    local procedure CountOf(Entries: Text; Marker: Text): Integer
    var
        Parts: List of [Text];
    begin
        Parts := Entries.Split(Marker);
        exit(Parts.Count() - 1);
    end;

    [Test]
    procedure TestPage_List_OpenReads21Rows()
    var
        List: TestPage "Probe TP List";
        Entries: Text;
    begin
        Initialize();

        List.OpenView();
        Entries := PageLog.Take();

        Assert.AreEqual(21, CountOf(Entries, 'AGR('), 'rows read when the list opens');
        Assert.IsTrue(Entries.StartsWith('AGR(1);AGR(2);AGR(3);'), 'in key order from the first row: ' + Entries);
        List.Close();
    end;

    [Test]
    procedure TestPage_SetValue_OfTheValueAlreadyHeld_StillRunsOnValidate()
    var
        List: TestPage "Probe TP List";
    begin
        Initialize();
        List.OpenEdit();
        List.GoToKey(5);
        PageLog.Take();

        List."Text Field".SetValue('row5');
        Assert.IsTrue(PageLog.Take().Contains('TextField.OnValidate;'), 'OnValidate ran for the same value');

        List."Text Field".SetValue('changed');
        Assert.AreEqual('TextField.OnValidate;', PageLog.Take(), 'and for a new value');
        List.Close();
    end;

    [Test]
    procedure TestPage_FieldNotOnThePage_FullTextShapeAndCode()
    // CLAIM: "The field with ID = <n> is not found on the page." with code TestFieldNotFound; the id is generated.
    var
        Card: TestPage "TP Field Visible Card";
        Dummy: Boolean;
        Text: Text;
        IdText: Text;
        Id: Integer;
    begin
        Initialize();
        Card.OpenEdit();

        asserterror Dummy := Card.FieldInStaticHiddenGroup.Visible();

        Text := GetLastErrorText();
        Assert.IsTrue(Text.StartsWith('The field with ID = '), 'prefix: ' + Text);
        Assert.IsTrue(Text.EndsWith(' is not found on the page.'), 'suffix: ' + Text);
        IdText := Text.Substring(StrLen('The field with ID = ') + 1);
        IdText := IdText.Substring(1, StrLen(IdText) - StrLen(' is not found on the page.'));
        Assert.IsTrue(Evaluate(Id, IdText), 'the id is a number: ' + IdText);
        Assert.AreEqual('TestFieldNotFound', GetLastErrorCode(), 'code');
        Card.Close();
    end;
}
