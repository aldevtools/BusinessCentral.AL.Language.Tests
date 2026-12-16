// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-caption-method
// Scope: in-scope (Cloud). TestPart.Caption of a CardPart that shows a row.
// Fixtures used: Probe Observer (69160); own tables 81937 to 81939, pages 81940 to 81944, codeunit 81945
// local object: the parts under test (their page types, captions and source tables are what the cells measure) and the tables
//   they show, one with DataCaptionFields.
// Probe (found while measuring al-runner issue 10821, corpus PR 2237 OpenEdit_Host_CardPart_New): the caption TestPart.Caption()
//   reads on a CardPart of a Card that shows a row. A Card or Document page shows its caption, " - " and the row's data
//   caption; this file asks whether a CardPart does, one fact at a time from a CardPart of a Card on R1 of a table that holds
//   R2 and R1: the host moved to R2, a Caption property, a table with DataCaptionFields, no row in the part, and as controls a
//   ListPart of the same host, the host's own Caption() and the CardPart page opened by itself.
//   Every call that may raise goes through a TryFunction.
// Fact: TestPart.Caption() of a part reads the part page's caption alone, without " - " and a data caption, whatever row the
//   part shows and whatever caption source it has; the same page opened by itself adds the row's data caption.
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell) the host on R1 reads "LT CPC Host - R1", its CardPart shows R1:
//   - the CardPart: "LT CPC Info"; after the host's Next() to R2 (the part on R2): "LT CPC Info";
//   - a CardPart with Caption = 'LT CPC Other Caption': "LT CPC Other Caption";
//   - a CardPart over a table with DataCaptionFields = Name, on R1: "LT CPC Dcf Info"; with no row: "LT CPC Dcf Info";
//   - a ListPart: "LT CPC Lines";
//   - the CardPart page opened by itself with OpenEdit on R1: "LT CPC Info - R1".
//   Not measured: a part of a host opened with OpenView or by another route, a part below a part, a CaptionML or a caption set
//   with CurrPage.Caption on the part, a DataCaptionExpression on the part, a part after its own CurrPage.Update, and other
//   part page types.
// BC versions: 27-29

table 81937 "LT CPC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 81938 "LT CPC Dcf Row"
{
    DataClassification = SystemMetadata;
    DataCaptionFields = Name;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 81939 "LT CPC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

page 81940 "LT CPC Host"
{
    PageType = Card;
    SourceTable = "LT CPC Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
            part(Info; "LT CPC Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(Other; "LT CPC Other Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(Dcf; "LT CPC Dcf Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(Lines; "LT CPC Lines")
            {
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 81941 "LT CPC Info"
{
    PageType = CardPart;
    SourceTable = "LT CPC Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Name; Rec.Name) { }
        }
    }
}

page 81942 "LT CPC Other Info"
{
    PageType = CardPart;
    SourceTable = "LT CPC Row";
    Caption = 'LT CPC Other Caption';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Name; Rec.Name) { }
        }
    }
}

page 81943 "LT CPC Dcf Info"
{
    PageType = CardPart;
    SourceTable = "LT CPC Dcf Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Name; Rec.Name) { }
        }
    }
}

page 81944 "LT CPC Lines"
{
    PageType = ListPart;
    SourceTable = "LT CPC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Line No."; Rec."Line No.") { }
            }
        }
    }
}

codeunit 81945 "LT CPC Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The base cell: the CardPart of a Card on R1.
    [Test]
    procedure Host_OnR1_CardPart_Caption()
    var
        P: TestPage "LT CPC Host";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryHost(P, 'open', Result), Result);
        Note('HostCaption', TryHost(P, 'Caption', Result), Result);
        Note('PartNo', TryHost(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryHost(P, 'InfoCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPC Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPC Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host moved to R2 by Next().
    [Test]
    procedure Host_AfterNext_CardPart_Caption()
    var
        P: TestPage "LT CPC Host";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryHost(P, 'open', Result), Result);
        Note('next', TryHost(P, 'next', Result), Result);
        Note('HostCaption', TryHost(P, 'Caption', Result), Result);
        Note('PartNo', TryHost(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryHost(P, 'InfoCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('HostCaption', 'LT CPC Host - R2');
        Observer.Expect('PartNo', 'R2');
        Observer.Expect('PartCaption', 'LT CPC Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart with a Caption property.
    [Test]
    procedure Host_OnR1_CaptionCardPart_Caption()
    var
        P: TestPage "LT CPC Host";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryHost(P, 'open', Result), Result);
        Note('PartNo', TryHost(P, 'OtherNo', Result), Result);
        Note('PartCaption', TryHost(P, 'OtherCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPC Other Caption');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over a table with DataCaptionFields = Name.
    [Test]
    procedure Host_OnR1_DcfCardPart_Caption()
    var
        P: TestPage "LT CPC Host";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryHost(P, 'open', Result), Result);
        Note('PartNo', TryHost(P, 'DcfNo', Result), Result);
        Note('PartCaption', TryHost(P, 'DcfCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPC Dcf Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over a table with DataCaptionFields = Name, with no row for R1 (control).
    [Test]
    procedure Host_OnR1_DcfCardPart_NoRow_Caption()
    var
        P: TestPage "LT CPC Host";
        Result: Text;
    begin
        Initialize(false);
        Note('open', TryHost(P, 'open', Result), Result);
        Note('PartNo', TryHost(P, 'DcfNo', Result), Result);
        Note('PartCaption', TryHost(P, 'DcfCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('PartNo', '');
        Observer.Expect('PartCaption', 'LT CPC Dcf Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart of the same host (control).
    [Test]
    procedure Host_OnR1_ListPart_Caption()
    var
        P: TestPage "LT CPC Host";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryHost(P, 'open', Result), Result);
        Note('PartLineNo', TryHost(P, 'LinesLineNo', Result), Result);
        Note('PartCaption', TryHost(P, 'LinesCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('PartLineNo', '10000');
        Observer.Expect('PartCaption', 'LT CPC Lines');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The CardPart page opened by itself with OpenEdit, on R1 (control).
    [Test]
    procedure OpenEdit_CardPartPage_OnR1_Caption()
    var
        P: TestPage "LT CPC Info";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryInfo(P, 'open', Result), Result);
        Note('No', TryInfo(P, 'No', Result), Result);
        Note('Caption', TryInfo(P, 'Caption', Result), Result);
        Note('close', TryInfo(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Caption', 'LT CPC Info - R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // R2, then R1 in the row tables, so the first row by key (R1) is not the first one inserted; lines 10000 and 20000 of R1.
    // WithDcf = false leaves the table with DataCaptionFields empty.
    local procedure Initialize(WithDcf: Boolean)
    var
        Row: Record "LT CPC Row";
        Dcf: Record "LT CPC Dcf Row";
        Line: Record "LT CPC Line";
    begin
        Row.DeleteAll();
        Dcf.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'R2';
        Row.Name := 'Second';
        Row.Insert();
        Row."No." := 'R1';
        Row.Name := 'First';
        Row.Insert();
        if WithDcf then begin
            Dcf."No." := 'R2';
            Dcf.Name := 'Second';
            Dcf.Insert();
            Dcf."No." := 'R1';
            Dcf.Name := 'First';
            Dcf.Insert();
        end;
        Line."Doc No." := 'R1';
        Line."Line No." := 10000;
        Line.Insert();
        Line."Line No." := 20000;
        Line.Insert();
    end;

    local procedure Note(ObservedName: Text; Read: Boolean; var Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure TryHost(var P: TestPage "LT CPC Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'next':
                Result := Format(P.Next());
            'Caption':
                Result := P.Caption();
            'InfoNo':
                Result := P.Info."No.".Value();
            'InfoCaption':
                Result := P.Info.Caption();
            'OtherNo':
                Result := P.Other."No.".Value();
            'OtherCaption':
                Result := P.Other.Caption();
            'DcfNo':
                Result := P.Dcf."No.".Value();
            'DcfCaption':
                Result := P.Dcf.Caption();
            'LinesLineNo':
                Result := P.Lines."Line No.".Value();
            'LinesCaption':
                Result := P.Lines.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInfo(var P: TestPage "LT CPC Info"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'No':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;
}
