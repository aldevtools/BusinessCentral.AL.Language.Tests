// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 64668 and 64671, page 64669, test codeunits 64670 and 64672
// local object: the CaptionClass expression of the table fields is the thing under test, so the table and page are own objects (standing rule 2)
// Probe: al-runner issue 8329 (a field whose CaptionClass expression reads that same field's FieldCaption).
// Area: a TABLE FIELD CaptionClass '3,' + FieldCaption(<field>) (area 3 = the text after the comma is the caption).
//   Shapes: the field reads its OWN FieldCaption (a Date field with a Caption, a Date field without a Caption, a Text field whose expression
//   appends ' x'), the field reads ANOTHER field's FieldCaption (a plain field), that other field has its own CaptionClass (one hop, reading a
//   plain field), and two fields that read each other (a cycle).
//   Readers: Rec.FieldCaption, FieldRef.Caption, a TestPage field Caption(). The ' x' text fields show how often the expression is evaluated:
//   each of them is read through its own sequence (one reader, then another) so the order of the readers is part of the case.
// Neighbours (not repeated here): CaptionClassOwnArea.al (an own area resolved by a subscriber), R6985FieldCaptionArea.al (FieldCaption of a literal own area).
// Facts, equal on BC 27.5, 28.5 and 29.0 (all asserted below):
// - A field whose CaptionClass is '3,' + FieldCaption(<its own field>) does not recurse. Rec.FieldCaption, FieldRef.Caption and a TestPage field Caption()
//   return the Caption of the field ('End Date'), or the field name when it has no Caption. Reading ANOTHER field's FieldCaption, also one hop
//   through a field that has its own CaptionClass, returns that field's Caption. Two fields that read each other do not recurse either; Rec.FieldCaption
//   returns each field's own Caption, FieldRef.Caption and a TestPage field Caption() return the other field's Caption (A gives 'Mutual B Cap', B gives
//   'Mutual A Cap'; Mutual_FieldRef_Caption, Mutual_TestPage_Caption).
// - Where the expression adds text (FieldCaption(own) + ' x'), the reader decides: Rec.FieldCaption gives 'Txt Rec x', FieldRef.Caption and the TestPage
//   give 'Txt FR x x' every time; the order of the readers does not change this.
// BC versions: 27, 28, 29

table 64668 "CP Self Caption"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "End Date"; Date)
        {
            Caption = 'End Date';
            CaptionClass = '3,' + FieldCaption("End Date");
        }
        field(3; "Other Src"; Date) { Caption = 'Other Src Cap'; }
        field(4; "Reads Other"; Date)
        {
            Caption = 'Reads Other Cap';
            CaptionClass = '3,' + FieldCaption("Other Src");
        }
        field(5; "Chain Base"; Date)
        {
            Caption = 'Chain Base Cap';
            CaptionClass = '3,' + FieldCaption("Other Src");
        }
        field(6; "Reads Chain"; Date)
        {
            Caption = 'Reads Chain Cap';
            CaptionClass = '3,' + FieldCaption("Chain Base");
        }
        field(7; "No Cap Self"; Date)
        {
            CaptionClass = '3,' + FieldCaption("No Cap Self");
        }
        field(8; "Txt Rec"; Text[30])
        {
            Caption = 'Txt Rec';
            CaptionClass = '3,' + FieldCaption("Txt Rec") + ' x';
        }
        field(9; "Txt FR"; Text[30])
        {
            Caption = 'Txt FR';
            CaptionClass = '3,' + FieldCaption("Txt FR") + ' x';
        }
        field(10; "Txt TP"; Text[30])
        {
            Caption = 'Txt TP';
            CaptionClass = '3,' + FieldCaption("Txt TP") + ' x';
        }
        field(11; "Txt PgRec"; Text[30])
        {
            Caption = 'Txt PgRec';
            CaptionClass = '3,' + FieldCaption("Txt PgRec") + ' x';
        }
        field(12; "Txt RecPg"; Text[30])
        {
            Caption = 'Txt RecPg';
            CaptionClass = '3,' + FieldCaption("Txt RecPg") + ' x';
        }
        field(13; "Txt RecFr"; Text[30])
        {
            Caption = 'Txt RecFr';
            CaptionClass = '3,' + FieldCaption("Txt RecFr") + ' x';
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 64669 "CP Self Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "CP Self Caption";

    layout
    {
        area(Content)
        {
            field("End Date"; Rec."End Date") { ApplicationArea = All; }
            field("Other Src"; Rec."Other Src") { ApplicationArea = All; }
            field("Reads Other"; Rec."Reads Other") { ApplicationArea = All; }
            field("Chain Base"; Rec."Chain Base") { ApplicationArea = All; }
            field("Reads Chain"; Rec."Reads Chain") { ApplicationArea = All; }
            field("No Cap Self"; Rec."No Cap Self") { ApplicationArea = All; }
            field("Txt Rec"; Rec."Txt Rec") { ApplicationArea = All; }
            field("Txt FR"; Rec."Txt FR") { ApplicationArea = All; }
            field("Txt TP"; Rec."Txt TP") { ApplicationArea = All; }
            field("Txt PgRec"; Rec."Txt PgRec") { ApplicationArea = All; }
            field("Txt RecPg"; Rec."Txt RecPg") { ApplicationArea = All; }
            field("Txt RecFr"; Rec."Txt RecFr") { ApplicationArea = All; }
        }
    }
}

codeunit 64670 "CP Self Caption Tests"
{
    Subtype = Test;

    [Test]
    procedure Self_FieldCaption_Record()
    var
        Rec: Record "CP Self Caption";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('end date', Rec.FieldCaption("End Date"));
        Observer.Observe('end date again', Rec.FieldCaption("End Date"));
        Observer.Observe('no cap self', Rec.FieldCaption("No Cap Self"));
        Observer.Observe('other src', Rec.FieldCaption("Other Src"));
        Observer.Observe('reads other', Rec.FieldCaption("Reads Other"));
        Observer.Observe('chain base', Rec.FieldCaption("Chain Base"));
        Observer.Observe('reads chain', Rec.FieldCaption("Reads Chain"));
        Observer.Observe('text 1', Rec.FieldCaption("Txt Rec"));
        Observer.Observe('text 2', Rec.FieldCaption("Txt Rec"));
        Observer.Observe('text 3', Rec.FieldCaption("Txt Rec"));
        Observer.Expect('end date', 'End Date');
        Observer.Expect('end date again', 'End Date');
        Observer.Expect('no cap self', 'No Cap Self');
        Observer.Expect('other src', 'Other Src Cap');
        Observer.Expect('reads other', 'Other Src Cap');
        Observer.Expect('chain base', 'Other Src Cap');
        Observer.Expect('reads chain', 'Other Src Cap');
        Observer.Expect('text 1', 'Txt Rec x');
        Observer.Expect('text 2', 'Txt Rec x');
        Observer.Expect('text 3', 'Txt Rec x');
        Observer.Verify();
    end;

    [Test]
    procedure Self_FieldCaption_FieldRef()
    var
        Rec: Record "CP Self Caption";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Observer: Codeunit "Probe Observer";
    begin
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(Rec.FieldNo("End Date"));
        Observer.Observe('end date', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("No Cap Self"));
        Observer.Observe('no cap self', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("Reads Other"));
        Observer.Observe('reads other', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("Reads Chain"));
        Observer.Observe('reads chain', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("Chain Base"));
        Observer.Observe('chain base', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("Txt FR"));
        Observer.Observe('text 1', FldRef.Caption);
        Observer.Observe('text 2', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("Txt FR"));
        Observer.Observe('text 3', FldRef.Caption);
        Observer.Expect('end date', 'End Date');
        Observer.Expect('no cap self', 'No Cap Self');
        Observer.Expect('reads other', 'Other Src Cap');
        Observer.Expect('reads chain', 'Other Src Cap');
        Observer.Expect('chain base', 'Other Src Cap');
        Observer.Expect('text 1', 'Txt FR x x');
        Observer.Expect('text 2', 'Txt FR x x');
        Observer.Expect('text 3', 'Txt FR x x');
        Observer.Verify();
    end;

    [Test]
    procedure Self_TestPage_Caption()
    var
        Card: TestPage "CP Self Card";
        Observer: Codeunit "Probe Observer";
    begin
        Card.OpenNew();
        Observer.Observe('end date', Card."End Date".Caption());
        Observer.Observe('end date again', Card."End Date".Caption());
        Observer.Observe('no cap self', Card."No Cap Self".Caption());
        Observer.Observe('other src', Card."Other Src".Caption());
        Observer.Observe('reads other', Card."Reads Other".Caption());
        Observer.Observe('chain base', Card."Chain Base".Caption());
        Observer.Observe('reads chain', Card."Reads Chain".Caption());
        Observer.Observe('text 1', Card."Txt TP".Caption());
        Observer.Observe('text 2', Card."Txt TP".Caption());
        Card.Close();
        Card.OpenNew();
        Observer.Observe('text 3 after reopen', Card."Txt TP".Caption());
        Card.Close();
        Observer.Expect('end date', 'End Date');
        Observer.Expect('end date again', 'End Date');
        Observer.Expect('no cap self', 'No Cap Self');
        Observer.Expect('other src', 'Other Src Cap');
        Observer.Expect('reads other', 'Other Src Cap');
        Observer.Expect('chain base', 'Other Src Cap');
        Observer.Expect('reads chain', 'Other Src Cap');
        Observer.Expect('text 1', 'Txt TP x x');
        Observer.Expect('text 2', 'Txt TP x x');
        Observer.Expect('text 3 after reopen', 'Txt TP x x');
        Observer.Verify();
    end;

    [Test]
    procedure Self_Order_PageThenRecordThenFieldRef()
    var
        Rec: Record "CP Self Caption";
        Card: TestPage "CP Self Card";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Observer: Codeunit "Probe Observer";
    begin
        Card.OpenNew();
        Observer.Observe('page', Card."Txt PgRec".Caption());
        Card.Close();
        Observer.Observe('rec', Rec.FieldCaption("Txt PgRec"));
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(Rec.FieldNo("Txt PgRec"));
        Observer.Observe('fieldref', FldRef.Caption);
        Observer.Expect('page', 'Txt PgRec x x');
        Observer.Expect('rec', 'Txt PgRec x');
        Observer.Expect('fieldref', 'Txt PgRec x x');
        Observer.Verify();
    end;

    [Test]
    procedure Self_Order_RecordThenPage()
    var
        Rec: Record "CP Self Caption";
        Card: TestPage "CP Self Card";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec', Rec.FieldCaption("Txt RecPg"));
        Card.OpenNew();
        Observer.Observe('page', Card."Txt RecPg".Caption());
        Card.Close();
        Observer.Observe('rec again', Rec.FieldCaption("Txt RecPg"));
        Observer.Expect('rec', 'Txt RecPg x');
        Observer.Expect('page', 'Txt RecPg x x');
        Observer.Expect('rec again', 'Txt RecPg x');
        Observer.Verify();
    end;

    [Test]
    procedure Self_Order_RecordThenFieldRef()
    var
        Rec: Record "CP Self Caption";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rec', Rec.FieldCaption("Txt RecFr"));
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(Rec.FieldNo("Txt RecFr"));
        Observer.Observe('fieldref', FldRef.Caption);
        Observer.Observe('rec again', Rec.FieldCaption("Txt RecFr"));
        Observer.Expect('rec', 'Txt RecFr x');
        Observer.Expect('fieldref', 'Txt RecFr x x');
        Observer.Expect('rec again', 'Txt RecFr x');
        Observer.Verify();
    end;
}

table 64671 "CP Mutual Caption"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Mutual A"; Date)
        {
            Caption = 'Mutual A Cap';
            CaptionClass = '3,' + FieldCaption("Mutual B");
        }
        field(3; "Mutual B"; Date)
        {
            Caption = 'Mutual B Cap';
            CaptionClass = '3,' + FieldCaption("Mutual A");
        }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

page 64673 "CP Mutual Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "CP Mutual Caption";

    layout
    {
        area(Content)
        {
            field("Mutual A"; Rec."Mutual A") { ApplicationArea = All; }
            field("Mutual B"; Rec."Mutual B") { ApplicationArea = All; }
        }
    }
}

codeunit 64672 "CP Mutual Caption Tests"
{
    Subtype = Test;

    [Test]
    procedure Mutual_FieldCaption()
    var
        Rec: Record "CP Mutual Caption";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mutual a', Rec.FieldCaption("Mutual A"));
        Observer.Observe('mutual b', Rec.FieldCaption("Mutual B"));
        Observer.Expect('mutual a', 'Mutual A Cap');
        Observer.Expect('mutual b', 'Mutual B Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Mutual_FieldRef_Caption()
    var
        Rec: Record "CP Mutual Caption";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Observer: Codeunit "Probe Observer";
    begin
        RecRef.GetTable(Rec);
        FldRef := RecRef.Field(Rec.FieldNo("Mutual A"));
        Observer.Observe('mutual a', FldRef.Caption);
        FldRef := RecRef.Field(Rec.FieldNo("Mutual B"));
        Observer.Observe('mutual b', FldRef.Caption);
        Observer.Expect('mutual a', 'Mutual B Cap');
        Observer.Expect('mutual b', 'Mutual A Cap');
        Observer.Verify();
    end;

    [Test]
    procedure Mutual_TestPage_Caption()
    var
        Card: TestPage "CP Mutual Card";
        Observer: Codeunit "Probe Observer";
    begin
        Card.OpenNew();
        Observer.Observe('mutual a', Card."Mutual A".Caption());
        Observer.Observe('mutual b', Card."Mutual B".Caption());
        Card.Close();
        Observer.Expect('mutual a', 'Mutual B Cap');
        Observer.Expect('mutual b', 'Mutual A Cap');
        Observer.Verify();
    end;
}
