// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects (enums WLS E1..E10, table WLS Row, pages WLS H, WLS Log, WLS Tests)
// Probe: from al-runner issue 8230 (a search page whose test filters a Boolean or Enum field with a text that starts with '='). The file measures, on a temporary List and Worksheet and a database List and Worksheet, a dropped "=" text on Enum fields with 1, 4 and 10 members, with and without captions equal to the names, and the text forms around the "=" (quotes, blanks, empty parts of a list, a CaptionML caption). The 1-member and 10-member fields are measured on temporary pages only; the database pages have 4-member cells only (three on the Worksheet, one on the List). Rows: 3 (first, middle and last member). Cursor goes to row 3 first.
// local object: the page shapes and the enums are what the tests check.
// What BC did: see the assertions (measured on a local BC sandbox; every assertion passed on each version below).
// BC versions: 27.5, 28.5, 29.0

enum 85017 "WLS E1"
{
    Extensible = true;

    value(0; Alpha) { }
}

enum 85024 "WLS E1 C"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha'; }
}

enum 85025 "WLS E4"
{
    Extensible = true;

    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
    value(3; Delta) { }
}

enum 85026 "WLS E4 C"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha'; }
    value(1; Beta) { Caption = 'Beta'; }
    value(2; Gamma) { Caption = 'Gamma'; }
    value(3; Delta) { Caption = 'Delta'; }
}

enum 85027 "WLS E10"
{
    Extensible = true;

    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
    value(3; Delta) { }
    value(4; Epsilon) { }
    value(5; Zeta) { }
    value(6; Eta) { }
    value(7; Theta) { }
    value(8; Iota) { }
    value(9; Kappa) { }
}

enum 85028 "WLS E10 C"
{
    Extensible = true;

    value(0; Alpha) { Caption = 'Alpha'; }
    value(1; Beta) { Caption = 'Beta'; }
    value(2; Gamma) { Caption = 'Gamma'; }
    value(3; Delta) { Caption = 'Delta'; }
    value(4; Epsilon) { Caption = 'Epsilon'; }
    value(5; Zeta) { Caption = 'Zeta'; }
    value(6; Eta) { Caption = 'Eta'; }
    value(7; Theta) { Caption = 'Theta'; }
    value(8; Iota) { Caption = 'Iota'; }
    value(9; Kappa) { Caption = 'Kappa'; }
}

enum 85029 "WLS EML"
{
    Extensible = true;

    value(0; Alpha) { }
    value(1; Beta) { CaptionML = ENU = 'Beta Doc', DEU = 'Beta DE'; }
    value(2; Gamma) { Caption = 'Gamma'; }
    value(3; Delta) { CaptionML = ENU = 'Delta Doc'; }
}

table 85200 "WLS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; F1; Enum "WLS E1") { }
        field(3; F1C; Enum "WLS E1 C") { }
        field(4; F4; Enum "WLS E4") { }
        field(5; F4C; Enum "WLS E4 C") { }
        field(6; F10; Enum "WLS E10") { }
        field(7; F10C; Enum "WLS E10 C") { }
        field(8; FML; Enum "WLS EML") { }
        field(9; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure Fill(Count: Integer)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Name := 'R1';
        Rec.F1 := "WLS E1".FromInteger(0);
        Rec.F1C := "WLS E1 C".FromInteger(0);
        Rec.F4 := "WLS E4".FromInteger(0);
        Rec.F4C := "WLS E4 C".FromInteger(0);
        Rec.F10 := "WLS E10".FromInteger(0);
        Rec.F10C := "WLS E10 C".FromInteger(0);
        Rec.FML := "WLS EML".FromInteger(0);
        Rec.Insert();
        Rec.Init();
        Rec.Id := 2;
        Rec.Name := 'R2';
        Rec.F1 := "WLS E1".FromInteger(0);
        Rec.F1C := "WLS E1 C".FromInteger(0);
        Rec.F4 := "WLS E4".FromInteger(2);
        Rec.F4C := "WLS E4 C".FromInteger(2);
        Rec.F10 := "WLS E10".FromInteger(5);
        Rec.F10C := "WLS E10 C".FromInteger(5);
        Rec.FML := "WLS EML".FromInteger(2);
        Rec.Insert();
        Rec.Init();
        Rec.Id := 3;
        Rec.Name := 'R3';
        Rec.F1 := "WLS E1".FromInteger(0);
        Rec.F1C := "WLS E1 C".FromInteger(0);
        Rec.F4 := "WLS E4".FromInteger(3);
        Rec.F4C := "WLS E4 C".FromInteger(3);
        Rec.F10 := "WLS E10".FromInteger(9);
        Rec.F10C := "WLS E10 C".FromInteger(9);
        Rec.FML := "WLS EML".FromInteger(3);
        Rec.Insert();
    end;
}

page 85032 "WLS H WT"
{
    PageType = Worksheet;
    SourceTable = "WLS Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLS H WT';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(F1Ctl; Rec.F1) { ApplicationArea = All; }
                field(F1CCtl; Rec.F1C) { ApplicationArea = All; }
                field(F4Ctl; Rec.F4) { ApplicationArea = All; }
                field(F4CCtl; Rec.F4C) { ApplicationArea = All; }
                field(F10Ctl; Rec.F10) { ApplicationArea = All; }
                field(F10CCtl; Rec.F10C) { ApplicationArea = All; }
                field(FMLCtl; Rec.FML) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLS Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLS Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85033 "WLS H WD"
{
    PageType = Worksheet;
    SourceTable = "WLS Row";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLS H WD';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(F1Ctl; Rec.F1) { ApplicationArea = All; }
                field(F1CCtl; Rec.F1C) { ApplicationArea = All; }
                field(F4Ctl; Rec.F4) { ApplicationArea = All; }
                field(F4CCtl; Rec.F4C) { ApplicationArea = All; }
                field(F10Ctl; Rec.F10) { ApplicationArea = All; }
                field(F10CCtl; Rec.F10C) { ApplicationArea = All; }
                field(FMLCtl; Rec.FML) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLS Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85034 "WLS H LT"
{
    PageType = List;
    SourceTable = "WLS Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLS H LT';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(F1Ctl; Rec.F1) { ApplicationArea = All; }
                field(F1CCtl; Rec.F1C) { ApplicationArea = All; }
                field(F4Ctl; Rec.F4) { ApplicationArea = All; }
                field(F4CCtl; Rec.F4C) { ApplicationArea = All; }
                field(F10Ctl; Rec.F10) { ApplicationArea = All; }
                field(F10CCtl; Rec.F10C) { ApplicationArea = All; }
                field(FMLCtl; Rec.FML) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "WLS Log";
                begin
                    Rec.Reset();
                    Rec.Fill(Log.Rows());
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLS Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 85035 "WLS H LD"
{
    PageType = List;
    SourceTable = "WLS Row";
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLS H LD';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(F1Ctl; Rec.F1) { ApplicationArea = All; }
                field(F1CCtl; Rec.F1C) { ApplicationArea = All; }
                field(F4Ctl; Rec.F4) { ApplicationArea = All; }
                field(F4CCtl; Rec.F4C) { ApplicationArea = All; }
                field(F10Ctl; Rec.F10) { ApplicationArea = All; }
                field(F10CCtl; Rec.F10C) { ApplicationArea = All; }
                field(FMLCtl; Rec.FML) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLS Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLS Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

codeunit 85262 "WLS Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        if Result = '' then
            exit('-');
        exit(Result);
    end;

    procedure SetRows(NewCount: Integer)
    begin
        RowCount := NewCount;
    end;

    procedure Rows(): Integer
    begin
        if RowCount = 0 then
            exit(6);
        exit(RowCount);
    end;
}

codeunit 85036 "WLS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WLS Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "WLS Row";
    begin
        Row.DeleteAll();
        Log.Take();
        ClearLastError();
    end;
    [TryFunction]
    local procedure TrySet_WT(var P: TestPage "WLS H WT"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'F1':
                P.Filter.SetFilter(F1, Txt);
            'F1C':
                P.Filter.SetFilter(F1C, Txt);
            'F4':
                P.Filter.SetFilter(F4, Txt);
            'F4C':
                P.Filter.SetFilter(F4C, Txt);
            'F10':
                P.Filter.SetFilter(F10, Txt);
            'F10C':
                P.Filter.SetFilter(F10C, Txt);
            'FML':
                P.Filter.SetFilter(FML, Txt);
        end;
    end;

    local procedure Run_WT(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLS H WT";
        Row: Record "WLS Row";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Log.Take();
        case Cell of
            'F1_plain_first':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F1', 'Alpha');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F1) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F1C_eq_first':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F1C', '=Alpha');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F1C) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_eq_mid':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=Gamma');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_plain_last':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', 'Delta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F10_plain_last':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F10', 'Kappa');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F10) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F10C_eq_last':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F10C', '=Kappa');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F10C) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                end;
            'F4_empty':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_unbal_open':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '="Alpha');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_quote':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '="Alpha"');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_blank_after':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '= Alpha');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_blank_only':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '= ');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_bare':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_eqeq':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '==Alpha');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_empty_end':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=Alpha|');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_two':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=Alpha|=Beta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_second_plain':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=Alpha|Beta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_second_unknown':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=Alpha|Nope');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_unknown':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=Nope');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_space':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', ' ');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_plain_pipe':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', 'Alpha|Beta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_ord':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'F4', '=0');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'FML_ml_eq_cap':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'FML', '=Beta Doc');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(FML) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'FML_ml_plain_name':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'FML', 'Beta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(FML) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'FML_ml_plain_cap':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WT(P, 'FML', 'Beta Doc');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(FML) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [Test]
    procedure Cell_WT_F1_plain_first()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F1_plain_first', Observer);
        Run_WT('View', 'F1_plain_first', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F1_plain_first.s2', 'Yes|Alpha|1');
        Observer.Expect('Edit.F1_plain_first.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F1_plain_first.next', 'Yes:2');
        Observer.Expect('Edit.F1_plain_first.first', 'Yes:1');
        Observer.Expect('Edit.F1_plain_first.ids', '1,2,3,0');
        Observer.Expect('View.F1_plain_first.s2', 'Yes|Alpha|1');
        Observer.Expect('View.F1_plain_first.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F1_plain_first.next', 'Yes:2');
        Observer.Expect('View.F1_plain_first.first', 'Yes:1');
        Observer.Expect('View.F1_plain_first.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F1C_eq_first()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F1C_eq_first', Observer);
        Run_WT('View', 'F1C_eq_first', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F1C_eq_first.s2', 'Yes||1');
        Observer.Expect('Edit.F1C_eq_first.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F1C_eq_first.next', 'Yes:2');
        Observer.Expect('Edit.F1C_eq_first.first', 'Yes:1');
        Observer.Expect('Edit.F1C_eq_first.ids', '1,2,3,0');
        Observer.Expect('View.F1C_eq_first.s2', 'Yes||1');
        Observer.Expect('View.F1C_eq_first.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F1C_eq_first.next', 'Yes:2');
        Observer.Expect('View.F1C_eq_first.first', 'Yes:1');
        Observer.Expect('View.F1C_eq_first.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_eq_mid()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_eq_mid', Observer);
        Run_WT('View', 'F4_eq_mid', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('Edit.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('Edit.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('Edit.F4_eq_mid.ids', '1,2,3,0');
        Observer.Expect('View.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('View.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('View.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('View.F4_eq_mid.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_plain_last()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_plain_last', Observer);
        Run_WT('View', 'F4_plain_last', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_plain_last.s2', 'Yes|Delta|3');
        Observer.Expect('Edit.F4_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.F4_plain_last.next', 'Yes:0');
        Observer.Expect('Edit.F4_plain_last.first', 'Yes:3');
        Observer.Expect('Edit.F4_plain_last.ids', '3,0');
        Observer.Expect('View.F4_plain_last.s2', 'Yes|Delta|3');
        Observer.Expect('View.F4_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.F4_plain_last.next', 'Yes:0');
        Observer.Expect('View.F4_plain_last.first', 'Yes:3');
        Observer.Expect('View.F4_plain_last.ids', '3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F10_plain_last()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F10_plain_last', Observer);
        Run_WT('View', 'F10_plain_last', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F10_plain_last.s2', 'Yes|Kappa|3');
        Observer.Expect('Edit.F10_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.F10_plain_last.next', 'Yes:0');
        Observer.Expect('Edit.F10_plain_last.first', 'Yes:3');
        Observer.Expect('Edit.F10_plain_last.ids', '3,0');
        Observer.Expect('View.F10_plain_last.s2', 'Yes|Kappa|3');
        Observer.Expect('View.F10_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.F10_plain_last.next', 'Yes:0');
        Observer.Expect('View.F10_plain_last.first', 'Yes:3');
        Observer.Expect('View.F10_plain_last.ids', '3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F10C_eq_last()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F10C_eq_last', Observer);
        Run_WT('View', 'F10C_eq_last', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F10C_eq_last.s2', 'Yes||1');
        Observer.Expect('Edit.F10C_eq_last.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F10C_eq_last.next', 'Yes:2');
        Observer.Expect('Edit.F10C_eq_last.first', 'Yes:1');
        Observer.Expect('Edit.F10C_eq_last.ids', '1,2,3,0');
        Observer.Expect('View.F10C_eq_last.s2', 'Yes||1');
        Observer.Expect('View.F10C_eq_last.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F10C_eq_last.next', 'Yes:2');
        Observer.Expect('View.F10C_eq_last.first', 'Yes:1');
        Observer.Expect('View.F10C_eq_last.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_nocall()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_nocall', Observer);
        Run_WT('View', 'F4_nocall', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_nocall.next', 'Yes:0');
        Observer.Expect('Edit.F4_nocall.first', 'Yes:1');
        Observer.Expect('Edit.F4_nocall.ids', '1,2,3,0');
        Observer.Expect('View.F4_nocall.next', 'Yes:0');
        Observer.Expect('View.F4_nocall.first', 'Yes:1');
        Observer.Expect('View.F4_nocall.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_empty()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_empty', Observer);
        Run_WT('View', 'F4_empty', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_empty.s2', 'Yes||1');
        Observer.Expect('Edit.F4_empty.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_empty.next', 'Yes:2');
        Observer.Expect('Edit.F4_empty.first', 'Yes:1');
        Observer.Expect('Edit.F4_empty.ids', '1,2,3,0');
        Observer.Expect('View.F4_empty.s2', 'Yes||1');
        Observer.Expect('View.F4_empty.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_empty.next', 'Yes:2');
        Observer.Expect('View.F4_empty.first', 'Yes:1');
        Observer.Expect('View.F4_empty.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_unbal_open()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_unbal_open', Observer);
        Run_WT('View', 'F4_f_unbal_open', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_unbal_open.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_unbal_open.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_unbal_open.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_unbal_open.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_unbal_open.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_unbal_open.s2', 'Yes||1');
        Observer.Expect('View.F4_f_unbal_open.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_unbal_open.next', 'Yes:2');
        Observer.Expect('View.F4_f_unbal_open.first', 'Yes:1');
        Observer.Expect('View.F4_f_unbal_open.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_quote()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_quote', Observer);
        Run_WT('View', 'F4_f_quote', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_quote.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_quote.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_quote.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_quote.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_quote.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_quote.s2', 'Yes||1');
        Observer.Expect('View.F4_f_quote.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_quote.next', 'Yes:2');
        Observer.Expect('View.F4_f_quote.first', 'Yes:1');
        Observer.Expect('View.F4_f_quote.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_blank_after()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_blank_after', Observer);
        Run_WT('View', 'F4_f_blank_after', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_blank_after.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_blank_after.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_blank_after.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_blank_after.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_blank_after.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_blank_after.s2', 'Yes||1');
        Observer.Expect('View.F4_f_blank_after.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_blank_after.next', 'Yes:2');
        Observer.Expect('View.F4_f_blank_after.first', 'Yes:1');
        Observer.Expect('View.F4_f_blank_after.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_blank_only()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_blank_only', Observer);
        Run_WT('View', 'F4_f_blank_only', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_blank_only.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_blank_only.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_blank_only.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_blank_only.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_blank_only.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_blank_only.s2', 'Yes||1');
        Observer.Expect('View.F4_f_blank_only.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_blank_only.next', 'Yes:2');
        Observer.Expect('View.F4_f_blank_only.first', 'Yes:1');
        Observer.Expect('View.F4_f_blank_only.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_bare()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_bare', Observer);
        Run_WT('View', 'F4_f_bare', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_bare.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_bare.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_bare.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_bare.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_bare.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_bare.s2', 'Yes||1');
        Observer.Expect('View.F4_f_bare.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_bare.next', 'Yes:2');
        Observer.Expect('View.F4_f_bare.first', 'Yes:1');
        Observer.Expect('View.F4_f_bare.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_eqeq()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_eqeq', Observer);
        Run_WT('View', 'F4_f_eqeq', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_eqeq.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_eqeq.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_eqeq.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_eqeq.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_eqeq.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_eqeq.s2', 'Yes||1');
        Observer.Expect('View.F4_f_eqeq.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_eqeq.next', 'Yes:2');
        Observer.Expect('View.F4_f_eqeq.first', 'Yes:1');
        Observer.Expect('View.F4_f_eqeq.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_empty_end()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_empty_end', Observer);
        Run_WT('View', 'F4_f_empty_end', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_empty_end.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_empty_end.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_empty_end.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_empty_end.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_empty_end.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_empty_end.s2', 'Yes||1');
        Observer.Expect('View.F4_f_empty_end.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_empty_end.next', 'Yes:2');
        Observer.Expect('View.F4_f_empty_end.first', 'Yes:1');
        Observer.Expect('View.F4_f_empty_end.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_two()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_two', Observer);
        Run_WT('View', 'F4_f_two', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_two.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_two.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_two.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_two.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_two.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_two.s2', 'Yes||1');
        Observer.Expect('View.F4_f_two.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_two.next', 'Yes:2');
        Observer.Expect('View.F4_f_two.first', 'Yes:1');
        Observer.Expect('View.F4_f_two.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_second_plain()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_second_plain', Observer);
        Run_WT('View', 'F4_f_second_plain', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_second_plain.s2', 'Yes|Beta|0');
        Observer.Expect('Edit.F4_f_second_plain.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.F4_f_second_plain.next', 'No:0');
        Observer.Expect('Edit.F4_f_second_plain.first', 'No:0');
        Observer.Expect('Edit.F4_f_second_plain.ids', '0');
        Observer.Expect('View.F4_f_second_plain.s2', 'Yes|Beta|0');
        Observer.Expect('View.F4_f_second_plain.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.F4_f_second_plain.next', 'No:0');
        Observer.Expect('View.F4_f_second_plain.first', 'No:0');
        Observer.Expect('View.F4_f_second_plain.ids', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_second_unknown()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_second_unknown', Observer);
        Run_WT('View', 'F4_f_second_unknown', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_second_unknown.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_second_unknown.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_second_unknown.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_second_unknown.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_second_unknown.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_second_unknown.s2', 'Yes||1');
        Observer.Expect('View.F4_f_second_unknown.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_second_unknown.next', 'Yes:2');
        Observer.Expect('View.F4_f_second_unknown.first', 'Yes:1');
        Observer.Expect('View.F4_f_second_unknown.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_unknown()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_unknown', Observer);
        Run_WT('View', 'F4_f_unknown', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_unknown.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_unknown.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_unknown.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_unknown.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_unknown.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_unknown.s2', 'Yes||1');
        Observer.Expect('View.F4_f_unknown.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_unknown.next', 'Yes:2');
        Observer.Expect('View.F4_f_unknown.first', 'Yes:1');
        Observer.Expect('View.F4_f_unknown.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_space()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_space', Observer);
        Run_WT('View', 'F4_f_space', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_space.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_space.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_space.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_space.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_space.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_space.s2', 'Yes||1');
        Observer.Expect('View.F4_f_space.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_space.next', 'Yes:2');
        Observer.Expect('View.F4_f_space.first', 'Yes:1');
        Observer.Expect('View.F4_f_space.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_plain_pipe()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_plain_pipe', Observer);
        Run_WT('View', 'F4_f_plain_pipe', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_plain_pipe.s2', 'Yes|Alpha|Beta|1');
        Observer.Expect('Edit.F4_f_plain_pipe.log2', 'H.Find:-;H.AGR:1;H.Next:1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_plain_pipe.next', 'Yes:0');
        Observer.Expect('Edit.F4_f_plain_pipe.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_plain_pipe.ids', '1,0');
        Observer.Expect('View.F4_f_plain_pipe.s2', 'Yes|Alpha|Beta|1');
        Observer.Expect('View.F4_f_plain_pipe.log2', 'H.Find:-;H.AGR:1;H.Next:1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_plain_pipe.next', 'Yes:0');
        Observer.Expect('View.F4_f_plain_pipe.first', 'Yes:1');
        Observer.Expect('View.F4_f_plain_pipe.ids', '1,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_F4_f_ord()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'F4_f_ord', Observer);
        Run_WT('View', 'F4_f_ord', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_ord.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_ord.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_ord.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_ord.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_ord.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_ord.s2', 'Yes||1');
        Observer.Expect('View.F4_f_ord.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_ord.next', 'Yes:2');
        Observer.Expect('View.F4_f_ord.first', 'Yes:1');
        Observer.Expect('View.F4_f_ord.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_FML_ml_eq_cap()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'FML_ml_eq_cap', Observer);
        Run_WT('View', 'FML_ml_eq_cap', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.FML_ml_eq_cap.s2', 'Yes||1');
        Observer.Expect('Edit.FML_ml_eq_cap.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.FML_ml_eq_cap.next', 'Yes:2');
        Observer.Expect('Edit.FML_ml_eq_cap.first', 'Yes:1');
        Observer.Expect('Edit.FML_ml_eq_cap.ids', '1,2,3,0');
        Observer.Expect('View.FML_ml_eq_cap.s2', 'Yes||1');
        Observer.Expect('View.FML_ml_eq_cap.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.FML_ml_eq_cap.next', 'Yes:2');
        Observer.Expect('View.FML_ml_eq_cap.first', 'Yes:1');
        Observer.Expect('View.FML_ml_eq_cap.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_FML_ml_plain_name()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'FML_ml_plain_name', Observer);
        Run_WT('View', 'FML_ml_plain_name', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.FML_ml_plain_name.s2', 'Yes||1');
        Observer.Expect('Edit.FML_ml_plain_name.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.FML_ml_plain_name.next', 'Yes:2');
        Observer.Expect('Edit.FML_ml_plain_name.first', 'Yes:1');
        Observer.Expect('Edit.FML_ml_plain_name.ids', '1,2,3,0');
        Observer.Expect('View.FML_ml_plain_name.s2', 'Yes||1');
        Observer.Expect('View.FML_ml_plain_name.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.FML_ml_plain_name.next', 'Yes:2');
        Observer.Expect('View.FML_ml_plain_name.first', 'Yes:1');
        Observer.Expect('View.FML_ml_plain_name.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WT_FML_ml_plain_cap()
    begin
        Log.SetRows(0);
        Run_WT('Edit', 'FML_ml_plain_cap', Observer);
        Run_WT('View', 'FML_ml_plain_cap', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.FML_ml_plain_cap.s2', 'Yes|Beta Doc|0');
        Observer.Expect('Edit.FML_ml_plain_cap.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.FML_ml_plain_cap.next', 'No:0');
        Observer.Expect('Edit.FML_ml_plain_cap.first', 'No:0');
        Observer.Expect('Edit.FML_ml_plain_cap.ids', '0');
        Observer.Expect('View.FML_ml_plain_cap.s2', 'Yes|Beta Doc|0');
        Observer.Expect('View.FML_ml_plain_cap.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.FML_ml_plain_cap.next', 'No:0');
        Observer.Expect('View.FML_ml_plain_cap.first', 'No:0');
        Observer.Expect('View.FML_ml_plain_cap.ids', '0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_WD(var P: TestPage "WLS H WD"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'F1':
                P.Filter.SetFilter(F1, Txt);
            'F1C':
                P.Filter.SetFilter(F1C, Txt);
            'F4':
                P.Filter.SetFilter(F4, Txt);
            'F4C':
                P.Filter.SetFilter(F4C, Txt);
            'F10':
                P.Filter.SetFilter(F10, Txt);
            'F10C':
                P.Filter.SetFilter(F10C, Txt);
            'FML':
                P.Filter.SetFilter(FML, Txt);
        end;
    end;

    local procedure Run_WD(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLS H WD";
        Row: Record "WLS Row";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        Row.Fill(Log.Rows());
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        case Cell of
            'F4_eq_mid':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WD(P, 'F4', '=Gamma');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_plain_last':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WD(P, 'F4', 'Delta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_second_plain':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_WD(P, 'F4', '=Alpha|Beta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [Test]
    procedure Cell_WD_F4_eq_mid()
    begin
        Log.SetRows(0);
        Run_WD('Edit', 'F4_eq_mid', Observer);
        Run_WD('View', 'F4_eq_mid', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('Edit.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('Edit.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('Edit.F4_eq_mid.ids', '1,2,3,0');
        Observer.Expect('View.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('View.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('View.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('View.F4_eq_mid.ids', '1,2,3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WD_F4_plain_last()
    begin
        Log.SetRows(0);
        Run_WD('Edit', 'F4_plain_last', Observer);
        Run_WD('View', 'F4_plain_last', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_plain_last.s2', 'Yes|Delta|3');
        Observer.Expect('Edit.F4_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.F4_plain_last.next', 'Yes:0');
        Observer.Expect('Edit.F4_plain_last.first', 'Yes:3');
        Observer.Expect('Edit.F4_plain_last.ids', '3,0');
        Observer.Expect('View.F4_plain_last.s2', 'Yes|Delta|3');
        Observer.Expect('View.F4_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.F4_plain_last.next', 'Yes:0');
        Observer.Expect('View.F4_plain_last.first', 'Yes:3');
        Observer.Expect('View.F4_plain_last.ids', '3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_WD_F4_f_second_plain()
    begin
        Log.SetRows(0);
        Run_WD('Edit', 'F4_f_second_plain', Observer);
        Run_WD('View', 'F4_f_second_plain', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_second_plain.s2', 'Yes|Beta|0');
        Observer.Expect('Edit.F4_f_second_plain.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.F4_f_second_plain.next', 'No:0');
        Observer.Expect('Edit.F4_f_second_plain.first', 'No:0');
        Observer.Expect('Edit.F4_f_second_plain.ids', '0');
        Observer.Expect('View.F4_f_second_plain.s2', 'Yes|Beta|0');
        Observer.Expect('View.F4_f_second_plain.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.F4_f_second_plain.next', 'No:0');
        Observer.Expect('View.F4_f_second_plain.first', 'No:0');
        Observer.Expect('View.F4_f_second_plain.ids', '0');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_LT(var P: TestPage "WLS H LT"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'F1':
                P.Filter.SetFilter(F1, Txt);
            'F1C':
                P.Filter.SetFilter(F1C, Txt);
            'F4':
                P.Filter.SetFilter(F4, Txt);
            'F4C':
                P.Filter.SetFilter(F4C, Txt);
            'F10':
                P.Filter.SetFilter(F10, Txt);
            'F10C':
                P.Filter.SetFilter(F10C, Txt);
            'FML':
                P.Filter.SetFilter(FML, Txt);
        end;
    end;

    local procedure Run_LT(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLS H LT";
        Row: Record "WLS Row";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        P.Fill.Invoke();
        Log.Take();
        case Cell of
            'F4_eq_mid':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LT(P, 'F4', '=Gamma');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_plain_last':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LT(P, 'F4', 'Delta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F10C_eq_last':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LT(P, 'F10C', '=Kappa');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F10C) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_bare':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LT(P, 'F4', '=');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'F4_f_second_plain':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LT(P, 'F4', '=Alpha|Beta');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'FML_ml_plain_cap':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LT(P, 'FML', 'Beta Doc');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(FML) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [Test]
    procedure Cell_LT_F4_eq_mid()
    begin
        Log.SetRows(0);
        Run_LT('Edit', 'F4_eq_mid', Observer);
        Run_LT('View', 'F4_eq_mid', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('Edit.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('Edit.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('Edit.F4_eq_mid.ids', '1,2,3,0');
        Observer.Expect('View.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('View.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('View.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('View.F4_eq_mid.ids', '1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_LT_F4_plain_last()
    begin
        Log.SetRows(0);
        Run_LT('Edit', 'F4_plain_last', Observer);
        Run_LT('View', 'F4_plain_last', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_plain_last.s2', 'Yes|Delta|3');
        Observer.Expect('Edit.F4_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.F4_plain_last.next', 'Yes:0');
        Observer.Expect('Edit.F4_plain_last.first', 'Yes:3');
        Observer.Expect('Edit.F4_plain_last.ids', '3,0');
        Observer.Expect('View.F4_plain_last.s2', 'Yes|Delta|3');
        Observer.Expect('View.F4_plain_last.log2', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.F4_plain_last.next', 'No:3');
        Observer.Expect('View.F4_plain_last.first', 'Yes:3');
        Observer.Expect('View.F4_plain_last.ids', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_LT_F10C_eq_last()
    begin
        Log.SetRows(0);
        Run_LT('Edit', 'F10C_eq_last', Observer);
        Run_LT('View', 'F10C_eq_last', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F10C_eq_last.s2', 'Yes||1');
        Observer.Expect('Edit.F10C_eq_last.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F10C_eq_last.next', 'Yes:2');
        Observer.Expect('Edit.F10C_eq_last.first', 'Yes:1');
        Observer.Expect('Edit.F10C_eq_last.ids', '1,2,3,0');
        Observer.Expect('View.F10C_eq_last.s2', 'Yes||1');
        Observer.Expect('View.F10C_eq_last.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F10C_eq_last.next', 'Yes:2');
        Observer.Expect('View.F10C_eq_last.first', 'Yes:1');
        Observer.Expect('View.F10C_eq_last.ids', '1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_LT_F4_f_bare()
    begin
        Log.SetRows(0);
        Run_LT('Edit', 'F4_f_bare', Observer);
        Run_LT('View', 'F4_f_bare', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_bare.s2', 'Yes||1');
        Observer.Expect('Edit.F4_f_bare.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_f_bare.next', 'Yes:2');
        Observer.Expect('Edit.F4_f_bare.first', 'Yes:1');
        Observer.Expect('Edit.F4_f_bare.ids', '1,2,3,0');
        Observer.Expect('View.F4_f_bare.s2', 'Yes||1');
        Observer.Expect('View.F4_f_bare.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_f_bare.next', 'Yes:2');
        Observer.Expect('View.F4_f_bare.first', 'Yes:1');
        Observer.Expect('View.F4_f_bare.ids', '1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_LT_F4_f_second_plain()
    begin
        Log.SetRows(0);
        Run_LT('Edit', 'F4_f_second_plain', Observer);
        Run_LT('View', 'F4_f_second_plain', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_f_second_plain.s2', 'Yes|Beta|0');
        Observer.Expect('Edit.F4_f_second_plain.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.F4_f_second_plain.next', 'No:0');
        Observer.Expect('Edit.F4_f_second_plain.first', 'No:0');
        Observer.Expect('Edit.F4_f_second_plain.ids', '0');
        Observer.Expect('View.F4_f_second_plain.s2', 'Yes|Beta|');
        Observer.Expect('View.F4_f_second_plain.log2', 'H.Find:-;');
        Observer.Expect('View.F4_f_second_plain.next', 'No:');
        Observer.Expect('View.F4_f_second_plain.first', 'No:');
        Observer.Expect('View.F4_f_second_plain.ids', '');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_LT_FML_ml_plain_cap()
    begin
        Log.SetRows(0);
        Run_LT('Edit', 'FML_ml_plain_cap', Observer);
        Run_LT('View', 'FML_ml_plain_cap', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.FML_ml_plain_cap.s2', 'Yes|Beta Doc|0');
        Observer.Expect('Edit.FML_ml_plain_cap.log2', 'H.Find:-;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.FML_ml_plain_cap.next', 'No:0');
        Observer.Expect('Edit.FML_ml_plain_cap.first', 'No:0');
        Observer.Expect('Edit.FML_ml_plain_cap.ids', '0');
        Observer.Expect('View.FML_ml_plain_cap.s2', 'Yes|Beta Doc|');
        Observer.Expect('View.FML_ml_plain_cap.log2', 'H.Find:-;');
        Observer.Expect('View.FML_ml_plain_cap.next', 'No:');
        Observer.Expect('View.FML_ml_plain_cap.first', 'No:');
        Observer.Expect('View.FML_ml_plain_cap.ids', '');
        Observer.Verify();
    end;
    [TryFunction]
    local procedure TrySet_LD(var P: TestPage "WLS H LD"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'F1':
                P.Filter.SetFilter(F1, Txt);
            'F1C':
                P.Filter.SetFilter(F1C, Txt);
            'F4':
                P.Filter.SetFilter(F4, Txt);
            'F4C':
                P.Filter.SetFilter(F4C, Txt);
            'F10':
                P.Filter.SetFilter(F10, Txt);
            'F10C':
                P.Filter.SetFilter(F10C, Txt);
            'FML':
                P.Filter.SetFilter(FML, Txt);
        end;
    end;

    local procedure Run_LD(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLS H LD";
        Row: Record "WLS Row";
        Pfx: Text;
        Ids: Text;
        Val: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        Row.Fill(Log.Rows());
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        case Cell of
            'F4_eq_mid':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySet_LD(P, 'F4', '=Gamma');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(F4) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [Test]
    procedure Cell_LD_F4_eq_mid()
    begin
        Log.SetRows(0);
        Run_LD('Edit', 'F4_eq_mid', Observer);
        Run_LD('View', 'F4_eq_mid', Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('Edit.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('Edit.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('Edit.F4_eq_mid.ids', '1,2,3,0');
        Observer.Expect('View.F4_eq_mid.s2', 'Yes||1');
        Observer.Expect('View.F4_eq_mid.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.F4_eq_mid.next', 'Yes:2');
        Observer.Expect('View.F4_eq_mid.first', 'Yes:1');
        Observer.Expect('View.F4_eq_mid.ids', '1,2,3');
        Observer.Verify();
    end;
}
