// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N Line table and the LT R4N Data codeunit of
//   SelectionFilterNoRowRound4SortedAsc.al
// Probe (al-runner 12109): a ListPlus lookup page with one linked part. The OnValidate of a host control calls CurrPage.Update(false)
// inside the part. The control is bound to a table field (F) or to a page variable (V). Each test runs both and records what BC does.
// Rule of this file:
//   Both controls give the same text except for the record the page changes: with F, the host's OnModifyRecord (hM) and the table's
//   OnModify (tM) run at the close, before the read of the part row, and the table saves 3.
//   First = no move in the part, so it stands on the first row of its view. Last = the test calls Last() first.
//   P = primary key ascending, PD = primary key descending, K = SetCurrentKey(Cust), each set in the part's OnOpenPage.
//   E = editable part, R = read-only part. OK, CA = Cancel, END = the handler ends without a close.
//   A selection of 480 cells measured on BC 28.5 in a standalone app. BC 27 and BC 29 are not measured.
//   Not measured: page extensions and subscribers.
// BC versions: 27-29

// local object: the host table; the F control is bound to "Menu Fld"
table 79706 "LT R11 Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Link No."; Integer) { }
        field(3; "Menu Fld"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('tM');
    end;
}

// local object: fills the tables, keeps the sort of the part and holds the measured texts
codeunit 79707 "SFR11 Field Bound Data"
{
    SingleInstance = true;

    var
        CurrentSortKey: Text;

    procedure SetSortKey(NewSortKey: Text)
    begin
        CurrentSortKey := NewSortKey;
    end;

    procedure SortKey(): Text
    begin
        exit(CurrentSortKey);
    end;

    procedure Fill(Rows: Integer)
    var
        Head: Record "LT R11 Head";
        Lines: Codeunit "LT R4N Data";
        i: Integer;
    begin
        Lines.Fill(Rows);
        Head.DeleteAll();
        for i := 1 to 2 do begin
            Head.Init();
            Head."Entry No." := i;
            Head."Link No." := i;
            Head.Insert();
        end;
    end;

    // The measured text of one cell. Head is the text up to the close, with %1 for the control (F or V). Reads is what the close
    // logs after the two modify triggers, Row the line the part stands on at the end.
    procedure Expected(Head: Text; Arm: Text; Close: Text; Reads: Text; Row: Integer): Text
    var
        Closing: Text;
        Saved: Text;
    begin
        Saved := '0';
        if Arm = 'F' then begin
            Saved := '3';
            if Reads = '' then
                Reads := 'hM tM'
            else
                Reads := 'hM tM ' + Reads;
        end;
        case Close of
            'OK':
                Closing := 'OK[' + Reads + '] result=LookupOK after[]';
            'CA':
                Closing := 'CA[' + Reads + '] result=LookupCancel after[]';
            'END':
                Closing := 'END[] result=LookupCancel after[' + Reads + ']';
        end;
        exit(StrSubstNo(Head, Arm) + ' ' + Closing + ' sel{1~Doc: S1, Line No.: ' + Format(Row) + '} get{' + Format(Row) +
          '} log[] saved=' + Saved);
    end;

    procedure First2(): Text
    begin
        exit('open[hG hC R1 R2 R1] %1[hVal R1 R2 R1]');
    end;

    procedure First2Key(): Text
    begin
        exit('open[hG hC R1 R2 R1] %1[hVal R1 R1 R2 R1]');
    end;

    procedure First2Desc(): Text
    begin
        exit('open[hG hC R2 R1 R2] %1[hVal R2 R1 R2]');
    end;

    procedure Last2(): Text
    begin
        exit('open[hG hC R1 R2 R1] LAST=1[] %1[hVal R2 R2 R1]');
    end;

    procedure Last2Desc(): Text
    begin
        exit('open[hG hC R2 R1 R2] LAST=1[] %1[hVal R1 R1 R2]');
    end;

    procedure First22(): Text
    begin
        exit('open[hG hC R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] ' +
          '%1[hVal R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1]');
    end;

    procedure First22Key(): Text
    begin
        exit('open[hG hC R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] ' +
          '%1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1]');
    end;

    procedure First22Desc(): Text
    begin
        exit('open[hG hC R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R22] ' +
          '%1[hVal R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R22]');
    end;

    // the editable parts sorted P and K
    procedure Last22E(): Text
    begin
        exit('open[hG hC R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22] ' +
          '%1[hVal R22 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R22 R2 R1]');
    end;

    procedure Last22R(): Text
    begin
        exit('open[hG hC R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22] ' +
          '%1[hVal R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2]');
    end;

    procedure Last22RKey(): Text
    begin
        exit('open[hG hC R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22] ' +
          '%1[hVal R22 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2]');
    end;

    procedure Last22EDesc(): Text
    begin
        exit('open[hG hC R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R22] LAST=1[R3 R2 R1] ' +
          '%1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R1 R21 R22]');
    end;

    procedure Last22RDesc(): Text
    begin
        exit('open[hG hC R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R22] LAST=1[R3 R2 R1] ' +
          '%1[hVal R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21]');
    end;
}

// local object: the linked part, editable
page 79710 "LT R11 E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Data: Codeunit "SFR11 Field Bound Data";
    begin
        case Data.SortKey() of
            'PD':
                Rec.Ascending(false);
            'K':
                Rec.SetCurrentKey(Cust);
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Upd()
    begin
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    procedure Got(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.GetRecord(Line);
        exit(Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part, read-only
page 79711 "LT R11 R P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Data: Codeunit "SFR11 Field Bound Data";
    begin
        case Data.SortKey() of
            'PD':
                Rec.Ascending(false);
            'K':
                Rec.SetCurrentKey(Cust);
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Upd()
    begin
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    procedure Got(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.GetRecord(Line);
        exit(Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the editable part
page 79712 "LT R11 E H"
{
    PageType = ListPlus;
    SourceTable = "LT R11 Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        CurrPage.Lines.Page.Upd();
                    end;
                }
                field(FldCtl; Rec."Menu Fld")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        CurrPage.Lines.Page.Upd();
                    end;
                }
            }
            part(Lines; "LT R11 E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hG');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('hM');
        exit(true);
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GotText(): Text
    begin
        exit(CurrPage.Lines.Page.Got());
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host of the read-only part
page 79713 "LT R11 R H"
{
    PageType = ListPlus;
    SourceTable = "LT R11 Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        CurrPage.Lines.Page.Upd();
                    end;
                }
                field(FldCtl; Rec."Menu Fld")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        CurrPage.Lines.Page.Upd();
                    end;
                }
            }
            part(Lines; "LT R11 R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hG');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('hM');
        exit(true);
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GotText(): Text
    begin
        exit(CurrPage.Lines.Page.Got());
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

codeunit 79708 "SFR11 Field Bound E Tests"
{
    Subtype = Test;

    var
        Data: Codeunit "SFR11 Field Bound Data";
        Log: Codeunit "SH Trace";
        Script: List of [Text];
        Obs: Text;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_First_OK()
    begin
        Check('P', 2, false, 'OK', Data.First2(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_Last_OK()
    begin
        Check('P', 2, true, 'OK', Data.Last2(), 'R2', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_First_CA()
    begin
        Check('P', 2, false, 'CA', Data.First2(), 'R1 hG hC', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_Last_CA()
    begin
        Check('P', 2, true, 'CA', Data.Last2(), 'R2 R2 hG hC', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_First_END()
    begin
        Check('P', 2, false, 'END', Data.First2(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_Last_END()
    begin
        Check('P', 2, true, 'END', Data.Last2(), 'R2', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_22_First_OK()
    begin
        Check('P', 22, false, 'OK', Data.First22(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_22_Last_OK()
    begin
        Check('P', 22, true, 'OK', Data.Last22E(), 'R22', 22);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_2_First_OK()
    begin
        Check('PD', 2, false, 'OK', Data.First2Desc(), '', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_2_Last_OK()
    begin
        Check('PD', 2, true, 'OK', Data.Last2Desc(), 'R1', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_22_First_OK()
    begin
        Check('PD', 22, false, 'OK', Data.First22Desc(), '', 22);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_22_Last_OK()
    begin
        Check('PD', 22, true, 'OK', Data.Last22EDesc(), 'R1', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_2_First_OK()
    begin
        Check('K', 2, false, 'OK', Data.First2Key(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_2_Last_OK()
    begin
        Check('K', 2, true, 'OK', Data.Last2(), 'R2', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_22_First_OK()
    begin
        Check('K', 22, false, 'OK', Data.First22Key(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_22_Last_OK()
    begin
        Check('K', 22, true, 'OK', Data.Last22E(), 'R22', 22);
    end;

    local procedure Check(SortKey: Text; Rows: Integer; Last: Boolean; Close: Text; Head: Text; Reads: Text; Row: Integer)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Data.SetSortKey(SortKey);
        Observer.Observe('field', Run(Rows, Last, 'F', Close));
        Observer.Observe('variable', Run(Rows, Last, 'V', Close));
        Observer.Expect('field', Data.Expected(Head, 'F', Close, Reads, Row));
        Observer.Expect('variable', Data.Expected(Head, 'V', Close, Reads, Row));
        Observer.Verify();
    end;

    local procedure Run(Rows: Integer; Last: Boolean; Arm: Text; Close: Text): Text
    var
        Head: Record "LT R11 Head";
        Host: Page "LT R11 E H";
        Result: Action;
    begin
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Script);
        if Last then
            Script.Add('LAST');
        Script.Add(Arm);
        Script.Add(Close);
        Head.Get(1);
        Host.SetRecord(Head);
        Host.LookupMode(true);
        Result := Host.RunModal();
        Obs += 'result=' + Format(Result, 0, 9) + ' after[' + Log.Take() + '] ';
        Obs += 'sel{' + Host.SelText() + '} get{' + Host.GotText() + '} ';
        Head.Get(1);
        Obs += 'log[' + Log.Take() + '] saved=' + Format(Head."Menu Fld");
        exit(Obs);
    end;

    [ModalPageHandler]
    procedure HM(var Host: TestPage "LT R11 E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Script do begin
            Res := '';
            case Step of
                'V':
                    Host.MenuCtl.SetValue(3);
                'F':
                    Host.FldCtl.SetValue(3);
                'LAST':
                    Res := '=' + Format(Host.Lines.Last(), 0, 2);
                'OK':
                    Host.OK().Invoke();
                'CA':
                    Host.Cancel().Invoke();
            end;
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;
}

codeunit 79709 "SFR11 Field Bound R Tests"
{
    Subtype = Test;

    var
        Data: Codeunit "SFR11 Field Bound Data";
        Log: Codeunit "SH Trace";
        Script: List of [Text];
        Obs: Text;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_First_OK()
    begin
        Check('P', 2, false, 'OK', Data.First2(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_Last_OK()
    begin
        Check('P', 2, true, 'OK', Data.Last2(), 'R2', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_First_CA()
    begin
        Check('P', 2, false, 'CA', Data.First2(), 'R1 hG hC', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_Last_CA()
    begin
        Check('P', 2, true, 'CA', Data.Last2(), 'R2 R2 hG hC', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_First_END()
    begin
        Check('P', 2, false, 'END', Data.First2(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_2_Last_END()
    begin
        Check('P', 2, true, 'END', Data.Last2(), 'R2', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_22_First_OK()
    begin
        Check('P', 22, false, 'OK', Data.First22(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure P_22_Last_OK()
    begin
        Check('P', 22, true, 'OK', Data.Last22R(), 'R22', 22);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_2_First_OK()
    begin
        Check('PD', 2, false, 'OK', Data.First2Desc(), '', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_2_Last_OK()
    begin
        Check('PD', 2, true, 'OK', Data.Last2Desc(), 'R1', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_22_First_OK()
    begin
        Check('PD', 22, false, 'OK', Data.First22Desc(), '', 22);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure PD_22_Last_OK()
    begin
        Check('PD', 22, true, 'OK', Data.Last22RDesc(), 'R1', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_2_First_OK()
    begin
        Check('K', 2, false, 'OK', Data.First2Key(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_2_Last_OK()
    begin
        Check('K', 2, true, 'OK', Data.Last2(), 'R2', 2);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_22_First_OK()
    begin
        Check('K', 22, false, 'OK', Data.First22Key(), '', 1);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure K_22_Last_OK()
    begin
        Check('K', 22, true, 'OK', Data.Last22RKey(), 'R22', 22);
    end;

    local procedure Check(SortKey: Text; Rows: Integer; Last: Boolean; Close: Text; Head: Text; Reads: Text; Row: Integer)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Data.SetSortKey(SortKey);
        Observer.Observe('field', Run(Rows, Last, 'F', Close));
        Observer.Observe('variable', Run(Rows, Last, 'V', Close));
        Observer.Expect('field', Data.Expected(Head, 'F', Close, Reads, Row));
        Observer.Expect('variable', Data.Expected(Head, 'V', Close, Reads, Row));
        Observer.Verify();
    end;

    local procedure Run(Rows: Integer; Last: Boolean; Arm: Text; Close: Text): Text
    var
        Head: Record "LT R11 Head";
        Host: Page "LT R11 R H";
        Result: Action;
    begin
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Script);
        if Last then
            Script.Add('LAST');
        Script.Add(Arm);
        Script.Add(Close);
        Head.Get(1);
        Host.SetRecord(Head);
        Host.LookupMode(true);
        Result := Host.RunModal();
        Obs += 'result=' + Format(Result, 0, 9) + ' after[' + Log.Take() + '] ';
        Obs += 'sel{' + Host.SelText() + '} get{' + Host.GotText() + '} ';
        Head.Get(1);
        Obs += 'log[' + Log.Take() + '] saved=' + Format(Head."Menu Fld");
        exit(Obs);
    end;

    [ModalPageHandler]
    procedure HM(var Host: TestPage "LT R11 R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Script do begin
            Res := '';
            case Step of
                'V':
                    Host.MenuCtl.SetValue(3);
                'F':
                    Host.FldCtl.SetValue(3);
                'LAST':
                    Res := '=' + Format(Host.Lines.Last(), 0, 2);
                'OK':
                    Host.OK().Invoke();
                'CA':
                    Host.Cancel().Invoke();
            end;
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;
}
