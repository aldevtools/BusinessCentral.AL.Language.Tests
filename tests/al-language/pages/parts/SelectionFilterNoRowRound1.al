// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001), ALT Universal; own table 76174 and the pages, codeunits and page extensions LT R1B
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part. Page extensions, subscribers, host and part triggers,
//   CardPart and Page.Run around a part on no row; 2 to 50 rows; the call after a filter; sort key and temporary source; filter
//   sources on a key field; the first part read after a SetValue of a page variable of the host.
//   A cell is one string: step[part log], then sel{Cust/Doc/Line~Count~GetFilters} and get{Cust/Doc/Line}. Measured on BC 28.5.
// BC versions: 27-29

table 76174 "LT R1B Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Doc; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Cust; Integer) { DataClassification = SystemMetadata; }
        field(4; Kind; Code[1]) { DataClassification = SystemMetadata; }
        field(5; Alt; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Doc, "Line No.") { Clustered = true; }
        key(Link; Cust) { }
        key(AltKey; Alt) { }
    }
}

// local object: the rows: N lines of customer 1 (document S1, Alt descending), one line of customer 2 and one of customer 0
codeunit 76883 "LT R1B Data"
{
    procedure Fill(Rows: Integer; HostRows: Boolean)
    var
        Row: Record "ALT Universal";
        i: Integer;
    begin
        Row.DeleteAll();
        Clean();
        if HostRows then
            for i := 1 to 2 do begin
                Row.Init();
                Row."Entry No." := i;
                Row.Insert();
            end;
        for i := 1 to Rows do
            Add(1, 'S1', i);
        Add(2, 'S9', 100);
        Add(0, 'S0', 101);
    end;

    local procedure Clean()
    var
        Line: Record "LT R1B Line";
    begin
        Line.DeleteAll();
    end;

    local procedure Add(Cust: Integer; DocNo: Code[20]; LineNo: Integer)
    var
        Line: Record "LT R1B Line";
    begin
        Line.Init();
        Line.Doc := DocNo;
        Line."Line No." := LineNo;
        Line.Cust := Cust;
        Line.Kind := 'S';
        Line.Alt := 200 - LineNo;
        Line.Insert();
    end;
}

// local object: the linked part of shape ANone; its properties and triggers are what is measured
page 76114 "LT R1B ANone P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape ANone
page 76115 "LT R1B ANone H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B ANone P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76884 "LT R1B ANone Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B ANone H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B ANone H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B ANone H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B ANone H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B ANone H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B ANone H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B ANone H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B ANone H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B ANone H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B ANone H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B ANone H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B ANone H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B ANone H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B ANone H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_ANone_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunHandler')]
    procedure Page_NoRowR1_ANone_FilterRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, false, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[] after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HNone; its properties and triggers are what is measured
page 76116 "LT R1B HNone P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HNone
page 76117 "LT R1B HNone H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HNone P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76885 "LT R1B HNone Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HNone H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HNone H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HNone H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HNone H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HNone H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HNone H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HNone H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HNone H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HNone H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HNone H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HNone H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HNone H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HNone H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HNone H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HNone_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunHandler')]
    procedure Page_NoRowR1_HNone_HiddenRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, false, 'OK'));
        Observer.Expect('cell', 'open[] OK[] after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GNone; its properties and triggers are what is measured
page 76118 "LT R1B GNone P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GNone
page 76119 "LT R1B GNone H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GNone P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76886 "LT R1B GNone Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GNone H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GNone H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GNone H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GNone H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GNone H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GNone H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GNone H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GNone H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GNone H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GNone H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GNone H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GNone H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GNone H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GNone H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GNone_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunHandler')]
    procedure Page_NoRowR1_GNone_GuardRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, false, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[] after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape AHExtOpen; its properties and triggers are what is measured
page 76120 "LT R1B AHExtOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape AHExtOpen
page 76121 "LT R1B AHExtOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B AHExtOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76540 "LT R1B AHExtOpen HX" extends "LT R1B AHExtOpen H"
{
    trigger OnOpenPage()
    begin
        Log.Add('hxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76887 "LT R1B AHExtOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B AHExtOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B AHExtOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B AHExtOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B AHExtOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B AHExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B AHExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B AHExtOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B AHExtOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B AHExtOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B AHExtOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B AHExtOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B AHExtOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B AHExtOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B AHExtOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_AHExtOpen_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[hxopen] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HHExtOpen; its properties and triggers are what is measured
page 76122 "LT R1B HHExtOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HHExtOpen
page 76123 "LT R1B HHExtOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HHExtOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76541 "LT R1B HHExtOpen HX" extends "LT R1B HHExtOpen H"
{
    trigger OnOpenPage()
    begin
        Log.Add('hxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76888 "LT R1B HHExtOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HHExtOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HHExtOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HHExtOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HHExtOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HHExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HHExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HHExtOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HHExtOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HHExtOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HHExtOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HHExtOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HHExtOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HHExtOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HHExtOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HHExtOpen_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[hxopen] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GHExtOpen; its properties and triggers are what is measured
page 76124 "LT R1B GHExtOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GHExtOpen
page 76125 "LT R1B GHExtOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GHExtOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76542 "LT R1B GHExtOpen HX" extends "LT R1B GHExtOpen H"
{
    trigger OnOpenPage()
    begin
        Log.Add('hxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76889 "LT R1B GHExtOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GHExtOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GHExtOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GHExtOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GHExtOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GHExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GHExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GHExtOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GHExtOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GHExtOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GHExtOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GHExtOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GHExtOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GHExtOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GHExtOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GHExtOpen_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[hxopen F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape AHExtQuery; its properties and triggers are what is measured
page 76126 "LT R1B AHExtQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape AHExtQuery
page 76127 "LT R1B AHExtQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B AHExtQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76543 "LT R1B AHExtQuery HX" extends "LT R1B AHExtQuery H"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('hxquery');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76890 "LT R1B AHExtQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B AHExtQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B AHExtQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B AHExtQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B AHExtQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B AHExtQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B AHExtQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B AHExtQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B AHExtQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B AHExtQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B AHExtQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B AHExtQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B AHExtQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B AHExtQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B AHExtQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_AHExtQuery_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[hxquery] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HHExtQuery; its properties and triggers are what is measured
page 76128 "LT R1B HHExtQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HHExtQuery
page 76129 "LT R1B HHExtQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HHExtQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76544 "LT R1B HHExtQuery HX" extends "LT R1B HHExtQuery H"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('hxquery');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76891 "LT R1B HHExtQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HHExtQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HHExtQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HHExtQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HHExtQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HHExtQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HHExtQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HHExtQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HHExtQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HHExtQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HHExtQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HHExtQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HHExtQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HHExtQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HHExtQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HHExtQuery_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[hxquery] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GHExtQuery; its properties and triggers are what is measured
page 76130 "LT R1B GHExtQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GHExtQuery
page 76131 "LT R1B GHExtQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GHExtQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76545 "LT R1B GHExtQuery HX" extends "LT R1B GHExtQuery H"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('hxquery');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76892 "LT R1B GHExtQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GHExtQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GHExtQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GHExtQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GHExtQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GHExtQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GHExtQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GHExtQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GHExtQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GHExtQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GHExtQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GHExtQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GHExtQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GHExtQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GHExtQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GHExtQuery_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[hxquery] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APExtOpen; its properties and triggers are what is measured
page 76132 "LT R1B APExtOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APExtOpen
page 76133 "LT R1B APExtOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APExtOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76546 "LT R1B APExtOpen PX" extends "LT R1B APExtOpen P"
{
    trigger OnOpenPage()
    begin
        Log.Add('pxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76893 "LT R1B APExtOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APExtOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APExtOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APExtOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APExtOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APExtOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APExtOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APExtOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APExtOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APExtOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APExtOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APExtOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APExtOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APExtOpen_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[pxopen] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPExtOpen; its properties and triggers are what is measured
page 76134 "LT R1B HPExtOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPExtOpen
page 76135 "LT R1B HPExtOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPExtOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76547 "LT R1B HPExtOpen PX" extends "LT R1B HPExtOpen P"
{
    trigger OnOpenPage()
    begin
        Log.Add('pxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76894 "LT R1B HPExtOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPExtOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPExtOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPExtOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPExtOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPExtOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPExtOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPExtOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPExtOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPExtOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPExtOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPExtOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPExtOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPExtOpen_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPExtOpen; its properties and triggers are what is measured
page 76136 "LT R1B GPExtOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPExtOpen
page 76137 "LT R1B GPExtOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPExtOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76548 "LT R1B GPExtOpen PX" extends "LT R1B GPExtOpen P"
{
    trigger OnOpenPage()
    begin
        Log.Add('pxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76895 "LT R1B GPExtOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPExtOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPExtOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPExtOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPExtOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPExtOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPExtOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPExtOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPExtOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPExtOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPExtOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPExtOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPExtOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPExtOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPExtOpen_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[pxopen F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APExtAgr; its properties and triggers are what is measured
page 76138 "LT R1B APExtAgr P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APExtAgr
page 76139 "LT R1B APExtAgr H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APExtAgr P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76549 "LT R1B APExtAgr PX" extends "LT R1B APExtAgr P"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('pxagr');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76896 "LT R1B APExtAgr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APExtAgr H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APExtAgr H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APExtAgr H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APExtAgr H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APExtAgr H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APExtAgr H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APExtAgr H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APExtAgr H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APExtAgr H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APExtAgr H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APExtAgr H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APExtAgr H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APExtAgr H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APExtAgr H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APExtAgr_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[pxagr pxagr pxagr] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPExtAgr; its properties and triggers are what is measured
page 76140 "LT R1B HPExtAgr P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPExtAgr
page 76141 "LT R1B HPExtAgr H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPExtAgr P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76550 "LT R1B HPExtAgr PX" extends "LT R1B HPExtAgr P"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('pxagr');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76897 "LT R1B HPExtAgr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPExtAgr H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPExtAgr H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPExtAgr H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPExtAgr H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPExtAgr H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPExtAgr H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPExtAgr H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPExtAgr H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPExtAgr H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPExtAgr H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPExtAgr H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPExtAgr H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPExtAgr H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPExtAgr H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPExtAgr_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPExtAgr; its properties and triggers are what is measured
page 76142 "LT R1B GPExtAgr P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPExtAgr
page 76143 "LT R1B GPExtAgr H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPExtAgr P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76551 "LT R1B GPExtAgr PX" extends "LT R1B GPExtAgr P"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('pxagr');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76898 "LT R1B GPExtAgr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPExtAgr H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPExtAgr H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPExtAgr H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPExtAgr H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPExtAgr H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPExtAgr H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPExtAgr H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPExtAgr H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPExtAgr H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPExtAgr H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPExtAgr H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPExtAgr H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPExtAgr H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPExtAgr H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPExtAgr_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape AHSub; its properties and triggers are what is measured
page 76144 "LT R1B AHSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape AHSub
page 76145 "LT R1B AHSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B AHSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76900 "LT R1B AHSub HS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B AHSub H", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "ALT Universal")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('HevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B AHSub H", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "ALT Universal")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('HevR');
    end;
}

codeunit 76899 "LT R1B AHSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B AHSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B AHSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B AHSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B AHSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B AHSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B AHSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B AHSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B AHSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B AHSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B AHSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B AHSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B AHSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B AHSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B AHSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_AHSub_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[HevOpen HevR] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HHSub; its properties and triggers are what is measured
page 76146 "LT R1B HHSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HHSub
page 76147 "LT R1B HHSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HHSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75917 "LT R1B HHSub HS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B HHSub H", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "ALT Universal")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('HevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B HHSub H", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "ALT Universal")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('HevR');
    end;
}

codeunit 75916 "LT R1B HHSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HHSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HHSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HHSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HHSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HHSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HHSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HHSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HHSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HHSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HHSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HHSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HHSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HHSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HHSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HHSub_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[HevOpen HevR] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GHSub; its properties and triggers are what is measured
page 76148 "LT R1B GHSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GHSub
page 76149 "LT R1B GHSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GHSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75919 "LT R1B GHSub HS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B GHSub H", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "ALT Universal")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('HevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B GHSub H", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "ALT Universal")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('HevR');
    end;
}

codeunit 75918 "LT R1B GHSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GHSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GHSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GHSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GHSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GHSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GHSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GHSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GHSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GHSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GHSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GHSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GHSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GHSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GHSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GHSub_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[HevOpen HevR F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APSub; its properties and triggers are what is measured
page 76150 "LT R1B APSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APSub
page 76151 "LT R1B APSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75921 "LT R1B APSub PS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B APSub P", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B APSub P", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevR');
    end;
}

codeunit 75920 "LT R1B APSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APSub_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[PevOpen PevR PevR PevR] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPSub; its properties and triggers are what is measured
page 76152 "LT R1B HPSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPSub
page 76153 "LT R1B HPSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75923 "LT R1B HPSub PS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B HPSub P", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B HPSub P", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevR');
    end;
}

codeunit 75922 "LT R1B HPSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPSub_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPSub; its properties and triggers are what is measured
page 76154 "LT R1B GPSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPSub
page 76155 "LT R1B GPSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75925 "LT R1B GPSub PS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B GPSub P", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B GPSub P", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevR');
    end;
}

codeunit 75924 "LT R1B GPSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPSub_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[PevOpen F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape AHQuery; its properties and triggers are what is measured
page 76156 "LT R1B AHQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape AHQuery
page 76157 "LT R1B AHQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B AHQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('hquery');
        exit(true);
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75926 "LT R1B AHQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B AHQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B AHQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B AHQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B AHQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B AHQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B AHQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B AHQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B AHQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B AHQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B AHQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B AHQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B AHQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B AHQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B AHQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_AHQuery_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[hquery] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunHandler')]
    procedure Page_NoRowR1_AHQuery_FilterRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, false, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[hquery] after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HHQuery; its properties and triggers are what is measured
page 76158 "LT R1B HHQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HHQuery
page 76159 "LT R1B HHQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HHQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('hquery');
        exit(true);
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75927 "LT R1B HHQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HHQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HHQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HHQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HHQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HHQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HHQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HHQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HHQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HHQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HHQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HHQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HHQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HHQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HHQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HHQuery_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[hquery] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunHandler')]
    procedure Page_NoRowR1_HHQuery_HiddenRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, false, 'OK'));
        Observer.Expect('cell', 'open[] OK[hquery] after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GHQuery; its properties and triggers are what is measured
page 76160 "LT R1B GHQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GHQuery
page 76161 "LT R1B GHQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GHQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('hquery');
        exit(true);
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75928 "LT R1B GHQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GHQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GHQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GHQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GHQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GHQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GHQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GHQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GHQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GHQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GHQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GHQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GHQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GHQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GHQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GHQuery_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[hquery] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunHandler')]
    procedure Page_NoRowR1_GHQuery_GuardRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, false, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[hquery] after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape AHClose; its properties and triggers are what is measured
page 76162 "LT R1B AHClose P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape AHClose
page 76163 "LT R1B AHClose H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B AHClose P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('hclose');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75929 "LT R1B AHClose Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B AHClose H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B AHClose H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B AHClose H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B AHClose H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B AHClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B AHClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B AHClose H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B AHClose H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B AHClose H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B AHClose H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B AHClose H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B AHClose H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B AHClose H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B AHClose H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_AHClose_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[hclose] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HHClose; its properties and triggers are what is measured
page 76164 "LT R1B HHClose P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HHClose
page 76165 "LT R1B HHClose H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HHClose P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('hclose');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76652 "LT R1B HHClose Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HHClose H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HHClose H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HHClose H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HHClose H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HHClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HHClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HHClose H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HHClose H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HHClose H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HHClose H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HHClose H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HHClose H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HHClose H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HHClose H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HHClose_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[hclose] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GHClose; its properties and triggers are what is measured
page 76166 "LT R1B GHClose P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GHClose
page 76167 "LT R1B GHClose H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GHClose P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('hclose');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76653 "LT R1B GHClose Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GHClose H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GHClose H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GHClose H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GHClose H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GHClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GHClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GHClose H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GHClose H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GHClose H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GHClose H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GHClose H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GHClose H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GHClose H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GHClose H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GHClose_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[hclose] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APQuery; its properties and triggers are what is measured
page 76168 "LT R1B APQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('pquery');
        exit(true);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APQuery
page 76169 "LT R1B APQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76654 "LT R1B APQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APQuery_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[pquery] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPQuery; its properties and triggers are what is measured
page 76170 "LT R1B HPQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('pquery');
        exit(true);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPQuery
page 76171 "LT R1B HPQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76655 "LT R1B HPQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPQuery_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPQuery; its properties and triggers are what is measured
page 76172 "LT R1B GPQuery P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('pquery');
        exit(true);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPQuery
page 76051 "LT R1B GPQuery H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPQuery P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76656 "LT R1B GPQuery Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPQuery H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPQuery H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPQuery H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPQuery H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPQuery H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPQuery H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPQuery H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPQuery H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPQuery H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPQuery H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPQuery H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPQuery H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPQuery H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPQuery_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[pquery] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APClose; its properties and triggers are what is measured
page 76052 "LT R1B APClose P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('pclose');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APClose
page 76053 "LT R1B APClose H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APClose P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76657 "LT R1B APClose Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APClose H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APClose H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APClose H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APClose H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APClose H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APClose H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APClose H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APClose H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APClose H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APClose H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APClose H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APClose H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APClose_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[pclose] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPClose; its properties and triggers are what is measured
page 76054 "LT R1B HPClose P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('pclose');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPClose
page 76055 "LT R1B HPClose H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPClose P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76658 "LT R1B HPClose Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPClose H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPClose H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPClose H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPClose H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPClose H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPClose H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPClose H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPClose H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPClose H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPClose H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPClose H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPClose H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPClose_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPClose; its properties and triggers are what is measured
page 76056 "LT R1B GPClose P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnClosePage()
    begin
        Log.Add('pclose');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPClose
page 76057 "LT R1B GPClose H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPClose P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76659 "LT R1B GPClose Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPClose H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPClose H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPClose H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPClose H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPClose H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPClose H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPClose H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPClose H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPClose H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPClose H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPClose H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPClose H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPClose H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPClose_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off] OK[pclose] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APNew; its properties and triggers are what is measured
page 76058 "LT R1B APNew P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('pnew');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APNew
page 76059 "LT R1B APNew H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APNew P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76660 "LT R1B APNew Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APNew H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APNew H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APNew H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APNew H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APNew H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APNew H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APNew H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APNew H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APNew H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APNew H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APNew H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APNew H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APNew H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APNew H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APNew_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[pnew pnew] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPNew; its properties and triggers are what is measured
page 76060 "LT R1B HPNew P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('pnew');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPNew
page 76061 "LT R1B HPNew H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPNew P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76661 "LT R1B HPNew Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPNew H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPNew H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPNew H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPNew H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPNew H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPNew H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPNew H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPNew H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPNew H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPNew H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPNew H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPNew H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPNew H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPNew H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPNew_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPNew; its properties and triggers are what is measured
page 76062 "LT R1B GPNew P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('pnew');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPNew
page 76063 "LT R1B GPNew H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPNew P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76662 "LT R1B GPNew Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPNew H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPNew H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPNew H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPNew H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPNew H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPNew H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPNew H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPNew H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPNew H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPNew H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPNew H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPNew H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPNew H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPNew H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPNew_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F=><:off pnew pnew] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APInit; its properties and triggers are what is measured
page 76064 "LT R1B APInit P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('pinit');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APInit
page 76065 "LT R1B APInit H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APInit P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76663 "LT R1B APInit Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APInit H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APInit H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APInit H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APInit H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APInit H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APInit H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APInit H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APInit H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APInit H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APInit H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APInit H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APInit H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APInit H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APInit H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APInit_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[pinit] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPInit; its properties and triggers are what is measured
page 76066 "LT R1B HPInit P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('pinit');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPInit
page 76067 "LT R1B HPInit H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPInit P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76664 "LT R1B HPInit Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPInit H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPInit H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPInit H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPInit H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPInit H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPInit H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPInit H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPInit H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPInit H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPInit H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPInit H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPInit H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPInit H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPInit H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPInit_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[pinit]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPInit; its properties and triggers are what is measured
page 76068 "LT R1B GPInit P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('pinit');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPInit
page 76069 "LT R1B GPInit H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPInit P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76665 "LT R1B GPInit Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPInit H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPInit H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPInit H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPInit H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPInit H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPInit H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPInit H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPInit H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPInit H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPInit H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPInit H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPInit H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPInit H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPInit H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPInit_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[pinit F=><:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape APCard; its properties and triggers are what is measured
page 76070 "LT R1B APCard P"
{
    PageType = CardPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape APCard
page 76071 "LT R1B APCard H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B APCard P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76182 "LT R1B APCard Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B APCard H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B APCard H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B APCard H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B APCard H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B APCard H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B APCard H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B APCard H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B APCard H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B APCard H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B APCard H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B APCard H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B APCard H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B APCard H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B APCard H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_APCard_Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HPCard; its properties and triggers are what is measured
page 76072 "LT R1B HPCard P"
{
    PageType = CardPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape HPCard
page 76073 "LT R1B HPCard H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B HPCard P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = false;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76183 "LT R1B HPCard Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B HPCard H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B HPCard H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B HPCard H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B HPCard H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B HPCard H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B HPCard H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B HPCard H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B HPCard H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B HPCard H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B HPCard H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B HPCard H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B HPCard H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B HPCard H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B HPCard H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_HPCard_Hidden()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape GPCard; its properties and triggers are what is measured
page 76074 "LT R1B GPCard P"
{
    PageType = CardPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('F' + Which + ':off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the lookup host of shape GPCard
page 76075 "LT R1B GPCard H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B GPCard P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76184 "LT R1B GPCard Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B GPCard H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B GPCard H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B GPCard H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B GPCard H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B GPCard H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B GPCard H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B GPCard H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B GPCard H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B GPCard H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B GPCard H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B GPCard H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B GPCard H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B GPCard H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B GPCard H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_GPCard_Guard()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[F-:off] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape CntFNA; its properties and triggers are what is measured
page 76076 "LT R1B CntFNA P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape CntFNA
page 76077 "LT R1B CntFNA H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B CntFNA P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76185 "LT R1B CntFNA Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B CntFNA H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B CntFNA H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B CntFNA H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B CntFNA H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B CntFNA H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B CntFNA H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B CntFNA H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B CntFNA H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B CntFNA H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B CntFNA H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B CntFNA H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B CntFNA H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B CntFNA H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B CntFNA H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntFNA_N2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntFNA_N3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntFNA_N19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(19, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=0:19 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=0:19] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntFNA_N20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(20, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntFNA_N21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(21, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntFNA_N50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(50, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape CntA; its properties and triggers are what is measured
page 76078 "LT R1B CntA P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape CntA
page 76079 "LT R1B CntA H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B CntA P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76186 "LT R1B CntA Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B CntA H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B CntA H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B CntA H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B CntA H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B CntA H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B CntA H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B CntA H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B CntA H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B CntA H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B CntA H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B CntA H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B CntA H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B CntA H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B CntA H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntA_N2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1] F:S1[R1 R2] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntA_N3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F:S1[R1 R2 R3] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntA_N19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(19, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R1] F:S1[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntA_N20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(20, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] F:S1[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntA_N21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(21, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] F:S1[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_CntA_N50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(50, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] F:S1[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape Call; its properties and triggers are what is measured
page 76080 "LT R1B Call P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape Call
page 76081 "LT R1B Call H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B Call P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76187 "LT R1B Call Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B Call H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B Call H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B Call H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B Call H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B Call H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B Call H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B Call H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B Call H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B Call H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B Call H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B Call H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B Call H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B Call H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B Call H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_Ok()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_ValueTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,V,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] V=1[] V=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_Filter2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,F:S*,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] F:S*[F-:11 R1 N1=1:2 R2 N1=0:2] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] CA[R1 F=:11 R1] result=LookupCancel after[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] result=LookupCancel after[R1]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_Err()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,ERR'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] run![boom] after[R1]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_Call_HostValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S1,H,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=0:2] H=1[] OK[R1] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape KeyPK; its properties and triggers are what is measured
page 76082 "LT R1B KeyPK P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape KeyPK
page 76083 "LT R1B KeyPK H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B KeyPK P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76188 "LT R1B KeyPK Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B KeyPK H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B KeyPK H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B KeyPK H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B KeyPK H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B KeyPK H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B KeyPK H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B KeyPK H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B KeyPK H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B KeyPK H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B KeyPK H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B KeyPK H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B KeyPK H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B KeyPK H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B KeyPK H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyPK_All()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] V=1[] OK[R1] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyPK_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'L:2,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] L:2[F-:12 R2 N1=0:2] V=2[] OK[] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyPK_NoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F:S9[F-:01] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape KeyView; its properties and triggers are what is measured
page 76084 "LT R1B KeyView P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = sorting(Alt) where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape KeyView
page 76085 "LT R1B KeyView H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B KeyView P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76189 "LT R1B KeyView Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B KeyView H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B KeyView H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B KeyView H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B KeyView H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B KeyView H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B KeyView H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B KeyView H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B KeyView H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B KeyView H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B KeyView H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B KeyView H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B KeyView H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B KeyView H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B KeyView H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyView_All()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] F:S1[F-:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1] V=3[] OK[R3] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyView_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'L:2,V,OK'));
        Observer.Expect('cell', 'open[F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] L:2[F-:12 R2 N1=0:2] V=2[] OK[] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyView_NoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] F:S9[F-:03] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape KeyOpen; its properties and triggers are what is measured
page 76086 "LT R1B KeyOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('pOpen');
        Rec.SetCurrentKey(Alt);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape KeyOpen
page 76087 "LT R1B KeyOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B KeyOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76190 "LT R1B KeyOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B KeyOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B KeyOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B KeyOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B KeyOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B KeyOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B KeyOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B KeyOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B KeyOpen H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B KeyOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B KeyOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B KeyOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B KeyOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B KeyOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B KeyOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyOpen_All()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[pOpen F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] F:S1[F-:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1] V=3[] OK[R3] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyOpen_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'L:2,V,OK'));
        Observer.Expect('cell', 'open[pOpen F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] L:2[F-:12 R2 N1=0:2] V=2[] OK[] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyOpen_NoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[pOpen F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] F:S9[F-:03] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape KeyViewSub; its properties and triggers are what is measured
page 76088 "LT R1B KeyViewSub P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = sorting(Alt) where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape KeyViewSub
page 76089 "LT R1B KeyViewSub H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B KeyViewSub P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76191 "LT R1B KeyViewSub Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B KeyViewSub H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B KeyViewSub H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B KeyViewSub H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B KeyViewSub H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B KeyViewSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B KeyViewSub H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B KeyViewSub H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B KeyViewSub H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B KeyViewSub H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B KeyViewSub H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B KeyViewSub H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B KeyViewSub H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B KeyViewSub H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B KeyViewSub H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyViewSub_All()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] F:S1[F-:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1] V=3[] OK[R3] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyViewSub_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'L:2,V,OK'));
        Observer.Expect('cell', 'open[F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] L:2[F-:12 R2 N1=0:2] V=2[] OK[] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyViewSub_NoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[F=><:13 R3 N1=1:2 R2 N1=1:1 R1 N1=0:1 R3 N-1=0:3] F:S9[F-:03] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape KeyTemp; its properties and triggers are what is measured
page 76090 "LT R1B KeyTemp P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Source: Record "LT R1B Line";
    begin
        Log.Add('pOpen');
        Source.SetRange(Kind, 'S');
        if Source.FindSet() then
            repeat
                Rec := Source;
                Rec.Insert();
            until Source.Next() = 0;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape KeyTemp
page 76091 "LT R1B KeyTemp H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B KeyTemp P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76192 "LT R1B KeyTemp Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B KeyTemp H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B KeyTemp H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B KeyTemp H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B KeyTemp H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B KeyTemp H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B KeyTemp H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B KeyTemp H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B KeyTemp H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B KeyTemp H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B KeyTemp H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B KeyTemp H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B KeyTemp H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B KeyTemp H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B KeyTemp H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyTemp_All()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S1,V,OK'));
        Observer.Expect('cell', 'open[pOpen F=>:0100 F=><:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] F:S1[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] V=1[] OK[R1] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyTemp_One()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'L:2,V,OK'));
        Observer.Expect('cell', 'open[pOpen F=>:0100 F=><:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] L:2[F-:12 R2 N1=0:2] V=2[] OK[] result=LookupOK after[] sel{0//0~1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_KeyTemp_NoRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(3, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[pOpen F=>:0100 F=><:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] F:S9[F-:01] OK[] result=LookupOK after[] sel{0//0~0~Doc: S9, Line No.: 0} get{0/S9/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape FRange; its properties and triggers are what is measured
page 76092 "LT R1B FRange P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape FRange
page 76093 "LT R1B FRange H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B FRange P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76193 "LT R1B FRange Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B FRange H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B FRange H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B FRange H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B FRange H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B FRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B FRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B FRange H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B FRange H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B FRange H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B FRange H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B FRange H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B FRange H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B FRange H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B FRange H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_FRange_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S8..S9,OK'));
        Observer.Expect('cell', 'open[] F:S8..S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape FWild; its properties and triggers are what is measured
page 76094 "LT R1B FWild P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape FWild
page 76095 "LT R1B FWild H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B FWild P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75904 "LT R1B FWild Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B FWild H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B FWild H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B FWild H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B FWild H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B FWild H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B FWild H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B FWild H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B FWild H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B FWild H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B FWild H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B FWild H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B FWild H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B FWild H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B FWild H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_FWild_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:Z*,OK'));
        Observer.Expect('cell', 'open[] F:Z*[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape FLineRange; its properties and triggers are what is measured
page 76096 "LT R1B FLineRange P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape FLineRange
page 76097 "LT R1B FLineRange H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B FLineRange P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75905 "LT R1B FLineRange Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B FLineRange H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B FLineRange H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B FLineRange H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B FLineRange H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B FLineRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B FLineRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B FLineRange H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B FLineRange H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B FLineRange H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B FLineRange H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B FLineRange H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B FLineRange H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B FLineRange H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B FLineRange H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_FLineRange_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'L:8..9,OK'));
        Observer.Expect('cell', 'open[] L:8..9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape ViewDoc; its properties and triggers are what is measured
page 76098 "LT R1B ViewDoc P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'), Doc = const('S7'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape ViewDoc
page 76099 "LT R1B ViewDoc H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B ViewDoc P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75906 "LT R1B ViewDoc Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B ViewDoc H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B ViewDoc H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B ViewDoc H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B ViewDoc H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B ViewDoc H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B ViewDoc H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B ViewDoc H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B ViewDoc H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B ViewDoc H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B ViewDoc H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B ViewDoc H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B ViewDoc H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B ViewDoc H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B ViewDoc H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_ViewDoc_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: S7, Line No.: 0} get{0/S7/0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape ViewLine; its properties and triggers are what is measured
page 75862 "LT R1B ViewLine P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'), "Line No." = const(7));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape ViewLine
page 75863 "LT R1B ViewLine H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B ViewLine P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75907 "LT R1B ViewLine Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B ViewLine H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B ViewLine H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B ViewLine H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B ViewLine H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B ViewLine H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B ViewLine H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B ViewLine H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B ViewLine H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B ViewLine H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B ViewLine H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B ViewLine H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B ViewLine H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B ViewLine H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B ViewLine H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_ViewLine_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 7} get{0//7} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape SubConst; its properties and triggers are what is measured
page 75864 "LT R1B SubConst P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape SubConst
page 75865 "LT R1B SubConst H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B SubConst P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = where("Line No." = const(7));
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75908 "LT R1B SubConst Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B SubConst H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B SubConst H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B SubConst H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B SubConst H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B SubConst H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B SubConst H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B SubConst H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B SubConst H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B SubConst H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B SubConst H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B SubConst H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B SubConst H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B SubConst H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B SubConst H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_SubConst_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 7} get{0//7} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape OpenConst; its properties and triggers are what is measured
page 75866 "LT R1B OpenConst P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('pOpen');
        Rec.SetRange("Line No.", 7);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape OpenConst
page 75867 "LT R1B OpenConst H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B OpenConst P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75909 "LT R1B OpenConst Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B OpenConst H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B OpenConst H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B OpenConst H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B OpenConst H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B OpenConst H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B OpenConst H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B OpenConst H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B OpenConst H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B OpenConst H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B OpenConst H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B OpenConst H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B OpenConst H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B OpenConst H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B OpenConst H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_OpenConst_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[pOpen] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 7} get{0//7} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape OpenRange; its properties and triggers are what is measured
page 75868 "LT R1B OpenRange P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('pOpen');
        Rec.SetRange("Line No.", 7, 9);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape OpenRange
page 75869 "LT R1B OpenRange H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B OpenRange P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75910 "LT R1B OpenRange Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B OpenRange H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B OpenRange H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B OpenRange H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B OpenRange H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B OpenRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B OpenRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B OpenRange H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B OpenRange H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B OpenRange H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B OpenRange H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B OpenRange H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B OpenRange H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B OpenRange H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B OpenRange H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_OpenRange_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[pOpen] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape OpenWild; its properties and triggers are what is measured
page 75870 "LT R1B OpenWild P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('pOpen');
        Rec.SetFilter(Doc, 'Z*');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape OpenWild
page 75871 "LT R1B OpenWild H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B OpenWild P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75911 "LT R1B OpenWild Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B OpenWild H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B OpenWild H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B OpenWild H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B OpenWild H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B OpenWild H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B OpenWild H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B OpenWild H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B OpenWild H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B OpenWild H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B OpenWild H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B OpenWild H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B OpenWild H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B OpenWild H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B OpenWild H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_OpenWild_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[pOpen] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape OpenDocRange; its properties and triggers are what is measured
page 75872 "LT R1B OpenDocRange P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('pOpen');
        Rec.SetRange(Doc, 'S7', 'S8');
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape OpenDocRange
page 75873 "LT R1B OpenDocRange H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B OpenDocRange P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75912 "LT R1B OpenDocRange Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B OpenDocRange H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B OpenDocRange H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B OpenDocRange H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B OpenDocRange H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B OpenDocRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B OpenDocRange H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B OpenDocRange H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B OpenDocRange H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B OpenDocRange H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B OpenDocRange H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B OpenDocRange H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B OpenDocRange H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B OpenDocRange H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B OpenDocRange H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_OpenDocRange_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'OK'));
        Observer.Expect('cell', 'open[pOpen] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape ViewAndTest; its properties and triggers are what is measured
page 75874 "LT R1B ViewAndTest P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'), Doc = const('S7'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape ViewAndTest
page 75875 "LT R1B ViewAndTest H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(Lines; "LT R1B ViewAndTest P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75913 "LT R1B ViewAndTest Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B ViewAndTest H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B ViewAndTest H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B ViewAndTest H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B ViewAndTest H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B ViewAndTest H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B ViewAndTest H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B ViewAndTest H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B ViewAndTest H")
    begin
        Error('no menu');
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B ViewAndTest H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B ViewAndTest H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B ViewAndTest H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B ViewAndTest H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B ViewAndTest H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B ViewAndTest H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        Clear(Value);
        if TrySel(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + ']';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_ViewAndTest_Sel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'F:S9,OK'));
        Observer.Expect('cell', 'open[] F:S9[] OK[] result=LookupOK after[] sel{0//0~0~Doc: '''', Line No.: 0} get{0//0} sellog[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VNoOpen; its properties and triggers are what is measured
page 75876 "LT R1B VNoOpen P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VNoOpen
page 75877 "LT R1B VNoOpen H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VNoOpen P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 75914 "LT R1B VNoOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VNoOpen H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VNoOpen H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VNoOpen H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VNoOpen H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VNoOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VNoOpen H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VNoOpen H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VNoOpen H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VNoOpen H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VNoOpen H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VNoOpen H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VNoOpen H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VNoOpen H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VNoOpen H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VNoOpen_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] M[hValidate F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VMade; its properties and triggers are what is measured
page 75878 "LT R1B VMade P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VMade
page 75879 "LT R1B VMade H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VMade P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76105 "LT R1B VMade Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VMade H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VMade H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VMade H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VMade H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VMade H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VMade H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VMade H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VMade H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VMade H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VMade H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VMade H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VMade H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VMade_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] M[hValidate F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VShown; its properties and triggers are what is measured
page 75880 "LT R1B VShown P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Again()
    begin
        Log.Add('pAgain');
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VShown
page 75881 "LT R1B VShown H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        CurrPage.Lines.Page.Again();
                    end;
                }
            }
            part(Lines; "LT R1B VShown P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76106 "LT R1B VShown Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VShown H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VShown H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VShown H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VShown H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VShown H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VShown H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VShown H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VShown H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VShown H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VShown H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VShown H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VShown H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VShown_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] M[hValidate pAgain F=>:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VIdle; its properties and triggers are what is measured
page 75882 "LT R1B VIdle P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VIdle
page 75883 "LT R1B VIdle H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                    end;
                }
            }
            part(Lines; "LT R1B VIdle P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76107 "LT R1B VIdle Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VIdle H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VIdle H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VIdle H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VIdle H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VIdle H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VIdle H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VIdle H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VIdle H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VIdle H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VIdle H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VIdle H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VIdle H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VIdle H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VIdle H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VIdle_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] M[hValidate] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VCardMade; its properties and triggers are what is measured
page 75884 "LT R1B VCardMade P"
{
    PageType = CardPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VCardMade
page 75885 "LT R1B VCardMade H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VCardMade P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76108 "LT R1B VCardMade Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VCardMade H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VCardMade H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VCardMade H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VCardMade H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VCardMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VCardMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VCardMade H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VCardMade H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VCardMade H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VCardMade H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VCardMade H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VCardMade H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VCardMade H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VCardMade H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VCardMade_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen F-:11 R1] M[hValidate F=><:11 R1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VCardShown; its properties and triggers are what is measured
page 75886 "LT R1B VCardShown P"
{
    PageType = CardPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    procedure Again()
    begin
        Log.Add('pAgain');
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VCardShown
page 75887 "LT R1B VCardShown H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        CurrPage.Lines.Page.Again();
                    end;
                }
            }
            part(Lines; "LT R1B VCardShown P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76109 "LT R1B VCardShown Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VCardShown H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VCardShown H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VCardShown H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VCardShown H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VCardShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VCardShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VCardShown H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VCardShown H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VCardShown H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VCardShown H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VCardShown H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VCardShown H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VCardShown H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VCardShown H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VCardShown_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen F-:11 R1] M[hValidate pAgain F=:11 R1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VExtMade; its properties and triggers are what is measured
page 75888 "LT R1B VExtMade P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VExtMade
page 75889 "LT R1B VExtMade H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VExtMade P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76552 "LT R1B VExtMade PX" extends "LT R1B VExtMade P"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('pxagr');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76110 "LT R1B VExtMade Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VExtMade H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VExtMade H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VExtMade H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VExtMade H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VExtMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VExtMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VExtMade H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VExtMade H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VExtMade H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VExtMade H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VExtMade H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VExtMade H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VExtMade H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VExtMade H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VExtMade_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen F=><:11 R1 pxagr N1=1:2 R2 pxagr N1=0:2 R1 pxagr N-1=0:1] M[hValidate F=><:11 R1 pxagr N1=1:2 R2 pxagr N1=0:2 R1 pxagr N-1=0:1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VExtShown; its properties and triggers are what is measured
page 75890 "LT R1B VExtShown P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Again()
    begin
        Log.Add('pAgain');
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VExtShown
page 75891 "LT R1B VExtShown H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        CurrPage.Lines.Page.Again();
                    end;
                }
            }
            part(Lines; "LT R1B VExtShown P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

pageextension 76553 "LT R1B VExtShown PX" extends "LT R1B VExtShown P"
{
    trigger OnOpenPage()
    begin
        Log.Add('pxopen');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 76111 "LT R1B VExtShown Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VExtShown H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VExtShown H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VExtShown H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VExtShown H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VExtShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VExtShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VExtShown H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VExtShown H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VExtShown H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VExtShown H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VExtShown H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VExtShown H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VExtShown H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VExtShown H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VExtShown_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen pxopen F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] M[hValidate pAgain F=>:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VSubMade; its properties and triggers are what is measured
page 75892 "LT R1B VSubMade P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VSubMade
page 75893 "LT R1B VSubMade H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VSubMade P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76113 "LT R1B VSubMade PS"
{
    [EventSubscriber(ObjectType::Page, Page::"LT R1B VSubMade P", 'OnOpenPageEvent', '', false, false)]
    local procedure Opened(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R1B VSubMade P", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure Got(var Rec: Record "LT R1B Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('PevR');
    end;
}

codeunit 76112 "LT R1B VSubMade Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VSubMade H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VSubMade H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VSubMade H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VSubMade H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VSubMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VSubMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VSubMade H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VSubMade H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VSubMade H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VSubMade H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VSubMade H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VSubMade H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VSubMade H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VSubMade H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VSubMade_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen PevOpen F=><:11 R1 PevR N1=1:2 R2 PevR N1=0:2 R1 PevR N-1=0:1] M[hValidate F=><:11 R1 PevR N1=1:2 R2 PevR N1=0:2 R1 PevR N-1=0:1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VNewMade; its properties and triggers are what is measured
page 75894 "LT R1B VNewMade P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VNewMade
page 75895 "LT R1B VNewMade H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VNewMade P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76114 "LT R1B VNewMade Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VNewMade H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VNewMade H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VNewMade H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VNewMade H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VNewMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VNewMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VNewMade H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VNewMade H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VNewMade H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VNewMade H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VNewMade H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VNewMade H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VNewMade H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VNewMade H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, false);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VNewMade_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V'));
        Observer.Expect('cell', 'open[hopen] M[hValidate] V=[] V=[] result=LookupCancel after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VNewShown; its properties and triggers are what is measured
page 75896 "LT R1B VNewShown P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Again()
    begin
        Log.Add('pAgain');
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VNewShown
page 75897 "LT R1B VNewShown H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        CurrPage.Lines.Page.Again();
                    end;
                }
            }
            part(Lines; "LT R1B VNewShown P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 76115 "LT R1B VNewShown Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VNewShown H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VNewShown H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VNewShown H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VNewShown H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VNewShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VNewShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VNewShown H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VNewShown H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VNewShown H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VNewShown H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VNewShown H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VNewShown H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VNewShown H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VNewShown H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, false);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VNewShown_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V'));
        Observer.Expect('cell', 'open[hopen] M[hValidate pAgain] V=[] V=[] result=LookupCancel after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VAgrMade; its properties and triggers are what is measured
page 75898 "LT R1B VAgrMade P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VAgrMade
page 75899 "LT R1B VAgrMade H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        Shown := Menu = 1;
                    end;
                }
            }
            part(Lines; "LT R1B VAgrMade P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                Visible = Shown;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 77309 "LT R1B VAgrMade Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VAgrMade H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VAgrMade H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VAgrMade H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VAgrMade H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VAgrMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VAgrMade H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VAgrMade H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VAgrMade H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VAgrMade H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VAgrMade H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VAgrMade H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VAgrMade H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VAgrMade H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VAgrMade H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VAgrMade_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen R1 R2 R1] M[hValidate R1 R2 R1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}

// local object: the linked part of shape VAgrShown; its properties and triggers are what is measured
page 75900 "LT R1B VAgrShown P"
{
    PageType = ListPart;
    SourceTable = "LT R1B Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Again()
    begin
        Log.Add('pAgain');
        CurrPage.Update(false);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R1B Line";
        Result: Text;
    begin
        CurrPage.SetSelectionFilter(Sel);
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '~' + Format(Sel.Count()) + '~' + Sel.GetFilters();
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of shape VAgrShown
page 75901 "LT R1B VAgrShown H"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hValidate');
                        CurrPage.Lines.Page.Again();
                    end;
                }
            }
            part(Lines; "LT R1B VAgrShown P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('hopen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R1B Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
        Shown: Boolean;
}

codeunit 77310 "LT R1B VAgrShown Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Obs += Step + '[' + Log.Take() + '] '
        else
            Obs += Step + '![' + GetLastErrorText() + ' @ ' + Log.Take() + '] ';
        ClearLastError();
    end;

    local procedure Play(var Host: TestPage "LT R1B VAgrShown H")
    var
        Step: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do
            case true of
                StrPos(Step, 'F:') = 1:
                    StepDone(Step, TryFilter(Host, CopyStr(Step, 3)));
                StrPos(Step, 'L:') = 1:
                    StepDone(Step, TryLine(Host, CopyStr(Step, 3)));
                Step = 'V':
                    ReadPart(Host);
                Step = 'H':
                    StepDone('H=' + Host.RowNo.Value(), true);
                Step = 'M':
                    StepDone('M', TryMenu(Host));
                Step = 'ERR':
                    Error('boom');
                else
                    StepDone(Step, TryClose(Host, Step));
            end;
    end;

    local procedure ReadPart(var Host: TestPage "LT R1B VAgrShown H")
    var
        Value: Text;
        Ok: Boolean;
    begin
        Ok := TryRead(Host, Value);
        StepDone('V=' + Value, Ok);
    end;

    [ModalPageHandler]
    procedure ModalHandler(var Host: TestPage "LT R1B VAgrShown H")
    begin
        Play(Host);
    end;

    [PageHandler]
    procedure RunHandler(var Host: TestPage "LT R1B VAgrShown H")
    begin
        Play(Host);
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT R1B VAgrShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter(Doc, Value);
    end;

    [TryFunction]
    local procedure TryLine(var Host: TestPage "LT R1B VAgrShown H"; Value: Text)
    begin
        Host.Lines.Filter.SetFilter("Line No.", Value);
    end;

    [TryFunction]
    local procedure TryRead(var Host: TestPage "LT R1B VAgrShown H"; var Value: Text)
    begin
        Value := Host.Lines.LineNo.Value();
    end;

    [TryFunction]
    local procedure TryMenu(var Host: TestPage "LT R1B VAgrShown H")
    begin
        Host.MenuCtl.SetValue(1);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT R1B VAgrShown H"; Step: Text)
    begin
        if Step = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRunModal(var Host: Page "LT R1B VAgrShown H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT R1B VAgrShown H")
    begin
        Host.Run();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT R1B VAgrShown H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet(var Host: Page "LT R1B VAgrShown H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run(Rows: Integer; Modal: Boolean; Script: Text): Text
    var
        Data: Codeunit "LT R1B Data";
        Row: Record "ALT Universal";
        Host: Page "LT R1B VAgrShown H";
        Result: Action;
        Value: Text;
        Step: Text;
        Ok: Boolean;
    begin
        Data.Fill(Rows, true);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        if Row.Get(1) then
            Host.SetRecord(Row);
        Host.LookupMode(true);
        if Modal then begin
            Ok := TryRunModal(Host, Result);
            if Ok then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
        end else
            if not TryRun(Host) then
                Obs += 'run![' + GetLastErrorText() + '] ';
        ClearLastError();
        Obs += 'after[' + Log.Take() + '] ';
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler')]
    procedure Page_NoRowR1_VAgrShown_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run(2, true, 'M,V,V,OK'));
        Observer.Expect('cell', 'open[hopen R1 R2 R1] M[hValidate pAgain R1 R2 R1] V=1[] V=1[] OK[] result=LookupOK after[]');
        Observer.Verify();
    end;
}
