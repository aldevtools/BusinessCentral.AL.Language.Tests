// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-controls
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained table 75150, codeunit 75151, page 75152, test codeunit 75153; SH Trace (codeunit 53001)
// Probe (al-runner issue 7397): a page variable with the same name as a field of the source table, and a control bound to the
//   bare name: field(AmountCtl; Amount). Which one does the control bind, the page variable or the field? Shapes: Decimal
//   (Amount), Text (Description), a quoted name with a space ("Unit Code"), and a variable of another type than the field
//   (Qty: Text against an Integer field). Observed: the control's value after open and after GoToKey, its caption (the fields
//   have captions that differ from their names), a value typed with SetValue, what the control's OnValidate, OnAfterGetRecord
//   and OnClosePage read through the bare name and through Rec, the stored row after Close, and a CaptionClass expression that
//   reads the bare name. In the page's code a bare name binds to the field (AL 16 rejects `Qty := 'text'` with AL0122, so the
//   variables cannot be set from code and keep their default values); the control's value tells which one it shows.
// Facts of the PCV_BareVarField_* tests (CI, BC 27.5, 28.5 and 29.0 the same): the control binds the FIELD, not the
//   page variable: it shows the row values (100.00, rec desc,
//   RECU, 5) and the field captions, SetValue writes the field (stored row 42/typed desc/TYPU/9), and the bare name in OnValidate,
//   OnAfterGetRecord, OnClosePage and the CaptionClass expression reads the same value as Rec.
// More shapes (PageControl_BareName_* tests at the end; objects 66077..66096 in PAGBareVarPages.al): Card, NavigatePage, Document, List and a page
//   without PageType; controls directly in the area, in a group, in a nested group and in a repeater; a stored and a temporary source table;
//   15 pairs of a field type and a variable type, a FlowField among them; a protected variable, a Label and an array of the field's name; a
//   field of a table extension; a page extension's control over its own variable and over a protected variable of the base page; a
//   CaptionClass function on a control with the same name; and a table of another app.
//   Not covered: request pages, Worksheet and part pages, FactBox areas, and a procedure of the same name.
// Facts of these shapes (measured on a local BC 28.5 only, not on 27.5 or 29.0 until CI is green): the control binds the field in
//   every one: value, caption, SetValue and the stored row are the field's.
// local object: the probe needs a table whose field names are also page variable names
// BC versions: 27, 28, 29

#pragma warning disable AL0604
table 75150 "PCV VarField Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Amount; Decimal) { Caption = 'Row Amount Cap'; }
        field(3; Description; Text[50]) { Caption = 'Row Desc Cap'; }
        field(4; "Unit Code"; Code[10]) { Caption = 'Row Unit Cap'; }
        field(5; Qty; Integer) { Caption = 'Row Qty Cap'; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 75152 "PCV VarField Card"
{
    PageType = Card;
    SourceTable = "PCV VarField Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(AmountCtl; Amount)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V-amount bare=' + Format(Amount) + ' rec=' + Format(Rec.Amount));
                end;
            }
            field(DescCtl; Description)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V-desc bare=' + Description + ' rec=' + Rec.Description);
                end;
            }
            field(UnitCtl; "Unit Code")
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V-unit bare=' + "Unit Code" + ' rec=' + Rec."Unit Code");
                end;
            }
            field(QtyCtl; Qty)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V-qty bare=' + Format(Qty) + ' rec=' + Format(Rec.Qty));
                end;
            }
            field(CaptionCtl; Rec."No.")
            {
                ApplicationArea = All;
                CaptionClass = '3,cc ' + Format(Amount);
            }
        }
    }

    var
        Log: Codeunit "SH Trace";
        Amount: Decimal;
        Description: Text[50];
        "Unit Code": Code[10];
        Qty: Text[30];

    trigger OnOpenPage()
    begin
        Log.Add('open rec=' + Format(Rec.Amount) + '/' + Rec.Description + '/' + Rec."Unit Code" + '/' + Format(Rec.Qty));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr ' + Rec."No." + ' bare=' + Format(Amount) + '/' + Description + '/' + "Unit Code" + '/' + Format(Qty) +
            ' rec=' + Format(Rec.Amount) + '/' + Rec.Description + '/' + Rec."Unit Code" + '/' + Format(Rec.Qty));
    end;

    trigger OnClosePage()
    begin
        Log.Add('close bare=' + Format(Amount) + '/' + Description + '/' + "Unit Code" + '/' + Format(Qty) +
            ' rec=' + Format(Rec.Amount) + '/' + Rec.Description + '/' + Rec."Unit Code" + '/' + Format(Rec.Qty));
    end;
}
#pragma warning restore AL0604

codeunit 75153 "PCV VarField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "PCV VarField Row";
        Log: Codeunit "SH Trace";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."No." := 'R1';
        Row.Amount := 100;
        Row.Description := 'rec desc';
        Row."Unit Code" := 'RECU';
        Row.Qty := 5;
        Row.Insert();
        Log.Take();
    end;

    local procedure RowText(): Text
    var
        Row: Record "PCV VarField Row";
    begin
        if not Row.Get('R1') then
            exit('no row');
        exit(Format(Row.Amount) + '/' + Row.Description + '/' + Row."Unit Code" + '/' + Format(Row.Qty));
    end;

    // CLAIM: what the controls bound to a bare name that is both a page variable and a source field show, and their captions.
    [Test]
    procedure PCV_BareVarField_Read()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Card: TestPage "PCV VarField Card";
    begin
        Log.Reset();
        Seed();
        Card.OpenEdit();
        Observer.Observe('open amount', Card.AmountCtl.Value());
        Observer.Observe('open desc', Card.DescCtl.Value());
        Observer.Observe('open unit', Card.UnitCtl.Value());
        Observer.Observe('open qty', Card.QtyCtl.Value());
        Card.GoToKey('R1');
        Observer.Observe('row amount', Card.AmountCtl.Value());
        Observer.Observe('row desc', Card.DescCtl.Value());
        Observer.Observe('row unit', Card.UnitCtl.Value());
        Observer.Observe('row qty', Card.QtyCtl.Value());
        Observer.Observe('caption amount', Card.AmountCtl.Caption());
        Observer.Observe('caption desc', Card.DescCtl.Caption());
        Observer.Observe('caption unit', Card.UnitCtl.Caption());
        Observer.Observe('caption qty', Card.QtyCtl.Caption());
        Observer.Observe('captionclass', Card.CaptionCtl.Caption());
        Card.Close();
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', RowText());
        Observer.Expect('open amount', '100.00');
        Observer.Expect('open desc', 'rec desc');
        Observer.Expect('open unit', 'RECU');
        Observer.Expect('open qty', '5');
        Observer.Expect('row amount', '100.00');
        Observer.Expect('row desc', 'rec desc');
        Observer.Expect('row unit', 'RECU');
        Observer.Expect('row qty', '5');
        Observer.Expect('caption amount', 'Row Amount Cap');
        Observer.Expect('caption desc', 'Row Desc Cap');
        Observer.Expect('caption unit', 'Row Unit Cap');
        Observer.Expect('caption qty', 'Row Qty Cap');
        Observer.Expect('captionclass', 'cc 100');
        Observer.Expect('log', 'open rec=0///0;agr R1 bare=100/rec desc/RECU/5 rec=100/rec desc/RECU/5;agr R1 bare=100/rec desc/RECU/5 rec=100/rec desc/RECU/5;close bare=100/rec desc/RECU/5 rec=100/rec desc/RECU/5;');
        Observer.Expect('stored', '100/rec desc/RECU/5');
        Observer.Verify();
    end;

    // CLAIM: where a value typed into those controls goes: the page variable, the field, the stored row.
    [Test]
    procedure PCV_BareVarField_Write()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Card: TestPage "PCV VarField Card";
    begin
        Log.Reset();
        Seed();
        Card.OpenEdit();
        Card.GoToKey('R1');
        Log.Take();
        Card.AmountCtl.SetValue('42');
        Card.DescCtl.SetValue('typed desc');
        Card.UnitCtl.SetValue('TYPU');
        Card.QtyCtl.SetValue('9');
        Observer.Observe('typed amount', Card.AmountCtl.Value());
        Observer.Observe('typed desc', Card.DescCtl.Value());
        Observer.Observe('typed unit', Card.UnitCtl.Value());
        Observer.Observe('typed qty', Card.QtyCtl.Value());
        Observer.Observe('captionclass', Card.CaptionCtl.Caption());
        Card.Close();
        Observer.Observe('log', Log.Take());
        Observer.Observe('stored', RowText());
        Observer.Expect('typed amount', '42.00');
        Observer.Expect('typed desc', 'typed desc');
        Observer.Expect('typed unit', 'TYPU');
        Observer.Expect('typed qty', '9');
        Observer.Expect('captionclass', 'cc 42');
        Observer.Expect('log', 'V-amount bare=42 rec=42;V-desc bare=typed desc rec=typed desc;V-unit bare=TYPU rec=TYPU;V-qty bare=9 rec=9;close bare=42/typed desc/TYPU/9 rec=42/typed desc/TYPU/9;');
        Observer.Expect('stored', '42/typed desc/TYPU/9');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "PCV VarField Row";
        ShapeRow: Record "PAG BareVar Row";
        Trace: Codeunit "SH Trace";
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Row.DeleteAll();
        ShapeRow.DeleteAll();
        Trace.Reset();
    end;

    local procedure SeedShapeRow()
    var
        ShapeRow: Record "PAG BareVar Row";
    begin
        ShapeRow.InsertSample();
    end;

    local procedure ShapeRowText(): Text
    var
        ShapeRow: Record "PAG BareVar Row";
    begin
        ShapeRow.Get('R1');
        exit(ShapeRow.AsText());
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_AreaControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Area";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_AreaControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Area";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_AreaControl_TemporarySource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Area Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_AreaControl_TemporarySource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Area Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '100|rec desc|RECU|5|7|Yes|01/02/26| 3:04:05 AM|01/02/26 03:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_GroupControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_GroupControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_GroupControl_TemporarySource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Group Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_GroupControl_TemporarySource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Group Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '100|rec desc|RECU|5|7|Yes|01/02/26| 3:04:05 AM|01/02/26 03:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_NestedGroupControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Nested";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Card_NestedGroupControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Card Nested";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_AreaControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Area";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_AreaControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Area";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_AreaControl_TemporarySource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Area Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_AreaControl_TemporarySource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Area Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '100|rec desc|RECU|5|7|Yes|01/02/26| 3:04:05 AM|01/02/26 03:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_GroupControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_GroupControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_GroupControl_TemporarySource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Group Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NavigatePage_GroupControl_TemporarySource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Nav Group Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '100|rec desc|RECU|5|7|Yes|01/02/26| 3:04:05 AM|01/02/26 03:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Document_GroupControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Doc Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_Document_GroupControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Doc Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NoPageType_GroupControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar No Type Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_NoPageType_GroupControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar No Type Group";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_List_RepeaterControl_StoredSource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar List Rep";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_List_RepeaterControl_StoredSource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar List Rep";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5');
        Observer.Verify();
    end;

    // CLAIM: the controls show the values and captions of the source fields, not those of the page variables of the same names.
    [Test]
    procedure PageControl_BareName_List_RepeaterControl_TemporarySource_ShowsField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar List Rep Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('values', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value() + '|' + Pg.TotalCtl.Value());
        Observer.Observe('captions', Pg.AmountCtl.Caption() + '|' + Pg.DescCtl.Caption() + '|' + Pg.UnitCtl.Caption() + '|' + Pg.QtyCtl.Caption() + '|' +
            Pg.LineCountCtl.Caption() + '|' + Pg.ActiveCtl.Caption() + '|' + Pg.DueDateCtl.Caption() + '|' + Pg.DueTimeCtl.Caption() + '|' +
            Pg.ChangedCtl.Caption() + '|' + Pg.BigNoCtl.Caption() + '|' + Pg.RefIdCtl.Caption() + '|' + Pg.KindCtl.Caption() + '|' +
            Pg.StatusCtl.Caption() + '|' + Pg.RateCtl.Caption() + '|' + Pg.TotalCtl.Caption());
        Pg.Close();
        Observer.Expect('values', '100.00|rec desc|RECU|5|7|Yes|1/2/2026|3:04:05 AM|1/2/2026 3:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.50|100.00');
        Observer.Expect('captions', 'Row Amount Cap|Row Desc Cap|Row Unit Cap|Row Qty Cap|Row Count Cap|Row Active Cap|Row Date Cap|Row Time Cap|Row Changed Cap|Row Big Cap|Row Ref Cap|Row Kind Cap|Row Status Cap|Row Rate Cap|Row Total Cap');
        Observer.Verify();
    end;

    // CLAIM: values typed into the controls go to the source fields, not to the page variables of the same names.
    [Test]
    procedure PageControl_BareName_List_RepeaterControl_TemporarySource_WritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar List Rep Temp";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.UnitCtl.SetValue('TYPU');
        Pg.QtyCtl.SetValue('9');
        Pg.LineCountCtl.SetValue('8');
        Pg.ActiveCtl.SetValue('No');
        Pg.DueDateCtl.SetValue('02/04/27');
        Pg.DueTimeCtl.SetValue('5:06:07 PM');
        Pg.ChangedCtl.SetValue('02/04/2027 05:06 PM');
        Pg.BigNoCtl.SetValue('6000000000');
        Pg.RefIdCtl.SetValue('{33333333-4444-5555-6666-777777777777}');
        Pg.KindCtl.SetValue('Small');
        Pg.StatusCtl.SetValue('Closed');
        Pg.RateCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.AmountCtl.Value() + '|' + Pg.DescCtl.Value() + '|' + Pg.UnitCtl.Value() + '|' + Pg.QtyCtl.Value() + '|' +
            Pg.LineCountCtl.Value() + '|' + Pg.ActiveCtl.Value() + '|' + Pg.DueDateCtl.Value() + '|' + Pg.DueTimeCtl.Value() + '|' +
            Pg.ChangedCtl.Value() + '|' + Pg.BigNoCtl.Value() + '|' + Pg.RefIdCtl.Value() + '|' + Pg.KindCtl.Value() + '|' +
            Pg.StatusCtl.Value() + '|' + Pg.RateCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Observe('stored', ShapeRowText());
        Observer.Expect('typed', '42.00|typed desc|TYPU|9|8|No|2/4/2027|5:06:07 PM|2/4/2027 5:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.50');
        Observer.Expect('trace', 'V 42/42;V 9/9;close 42|typed desc|TYPU|9|8|No|02/04/27| 5:06:07 PM|02/04/27 05:06 PM|6000000000|{33333333-4444-5555-6666-777777777777}|Small|Closed|2.5;');
        Observer.Expect('stored', '100|rec desc|RECU|5|7|Yes|01/02/26| 3:04:05 AM|01/02/26 03:04 AM|5000000000|{11111111-2222-3333-4444-555555555555}|Large|Draft|1.5');
        Observer.Verify();
    end;

    // CLAIM: the page of al-runner issue 7397 (a wizard over a temporary table): the control is the source field, not the variable Amount.
    [Test]
    procedure PageControl_BareName_WizardWithCaptionClass_ShowsAndWritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar Reported";
    begin
        Initialize();
        Pg.OpenEdit();
        Observer.Observe('value', Pg.Amount.Value());
        Observer.Observe('caption', Pg.Amount.Caption());
        Pg.Amount.SetValue('42');
        Observer.Observe('typed', Pg.Amount.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Expect('value', '100.00');
        Observer.Expect('caption', 'Row Amount Cap Excl. VAT');
        Observer.Expect('typed', '42.00');
        Observer.Expect('trace', 'V 42/42;');
        Observer.Verify();
    end;

    // CLAIM: the source field wins over a protected variable, a Label and an array of its name, also when a table extension declares the field,
    //   and in a page extension over its own variable and over a protected variable of the base page.
    [Test]
    procedure PageControl_BareName_OtherDeclarations_ShowAndWriteField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "PAG BareVar Row";
        Pg: TestPage "PAG BareVar Kinds";
    begin
        Initialize();
        SeedShapeRow();
        Pg.OpenEdit();
        Pg.First();
        Observer.Observe('protected variable', Pg.AmountCtl.Value() + '|' + Pg.AmountCtl.Caption());
        Observer.Observe('label', Pg.DescCtl.Value() + '|' + Pg.DescCtl.Caption());
        Observer.Observe('array', Pg.CountCtl.Value() + '|' + Pg.CountCtl.Caption());
        Observer.Observe('table extension field', Pg.ExtAmountCtl.Value() + '|' + Pg.ExtAmountCtl.Caption());
        Observer.Observe('variable of the page extension', Pg.ExtUnitCtl.Value() + '|' + Pg.ExtUnitCtl.Caption());
        Observer.Observe('protected variable of the base page', Pg.ExtBaseAmountCtl.Value() + '|' + Pg.ExtBaseAmountCtl.Caption());
        Pg.AmountCtl.SetValue('42');
        Pg.DescCtl.SetValue('typed desc');
        Pg.CountCtl.SetValue('8');
        Pg.ExtAmountCtl.SetValue('4');
        Pg.ExtUnitCtl.SetValue('TYPU');
        Observer.Observe('typed, read by the page extension', Pg.ExtBaseAmountCtl.Value());
        Pg.Close();
        Row.Get('R1');
        Observer.Observe('stored', Format(Row.Amount) + '|' + Row.Description + '|' + Format(Row."Line Count") + '|' + Format(Row."Ext Amount") + '|' + Row."Unit Code");
        Observer.Expect('protected variable', '100.00|Row Amount Cap');
        Observer.Expect('label', 'rec desc|Row Desc Cap');
        Observer.Expect('array', '7|Row Count Cap');
        Observer.Expect('table extension field', '3.00|Ext Amount Cap');
        Observer.Expect('variable of the page extension', 'RECU|Row Unit Cap');
        Observer.Expect('protected variable of the base page', '100.00|Row Amount Cap');
        Observer.Expect('typed, read by the page extension', '42.00');
        Observer.Expect('stored', '42|typed desc|8|4|TYPU');
        Observer.Verify();
    end;

    // CLAIM: over a temporary table of another app (Payment Terms of the Base Application) the controls show the values and captions of the
    //   source fields, and typed values go to the fields.
    [Test]
    procedure PageControl_BareName_NavigatePage_AreaControl_TableOfAnotherApp_ShowsAndWritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar App Wizard";
    begin
        Initialize();
        Pg.OpenEdit();
        Observer.Observe('values', Pg.DescCtl.Value() + '|' + Pg.DiscountCtl.Value());
        Observer.Observe('captions', Pg.DescCtl.Caption() + '|' + Pg.DiscountCtl.Caption());
        Pg.DescCtl.SetValue('typed desc');
        Pg.DiscountCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.DescCtl.Value() + '|' + Pg.DiscountCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Expect('values', 'rec desc|5');
        Observer.Expect('captions', 'Description|Discount %');
        Observer.Expect('typed', 'typed desc|2.5');
        Observer.Expect('trace', 'close typed desc/2.5;');
        Observer.Verify();
    end;

    // CLAIM: over a temporary table of another app (Payment Terms of the Base Application) the controls show the values and captions of the
    //   source fields, and typed values go to the fields.
    [Test]
    procedure PageControl_BareName_Card_GroupControl_TableOfAnotherApp_ShowsAndWritesField()
    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "SH Trace";
        Pg: TestPage "PAG BareVar App Group";
    begin
        Initialize();
        Pg.OpenEdit();
        Observer.Observe('values', Pg.DescCtl.Value() + '|' + Pg.DiscountCtl.Value());
        Observer.Observe('captions', Pg.DescCtl.Caption() + '|' + Pg.DiscountCtl.Caption());
        Pg.DescCtl.SetValue('typed desc');
        Pg.DiscountCtl.SetValue('2.5');
        Observer.Observe('typed', Pg.DescCtl.Value() + '|' + Pg.DiscountCtl.Value());
        Pg.Close();
        Observer.Observe('trace', Trace.Take());
        Observer.Expect('values', 'rec desc|5');
        Observer.Expect('captions', 'Description|Discount %');
        Observer.Expect('typed', 'typed desc|2.5');
        Observer.Expect('trace', 'close typed desc/2.5;');
        Observer.Verify();
    end;
}
