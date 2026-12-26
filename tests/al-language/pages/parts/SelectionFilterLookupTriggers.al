// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001), ALT Universal; own table 76173, pages 75757-75789 and 75794, codeunits 79125-79142
// Probe (al-runner issues 12054, 12055): a ListPlus lookup page run modal with a linked ListPart. The test filters the part so that
//   no row, one row or all rows are left, the handler ends with OK, Cancel or neither, then the page's code reads the part's
//   selection: Copy(Rec), CurrPage.SetSelectionFilter and GetRecord. Question: which page triggers change the answer or the reads.
//   Shapes: Plain (no trigger; part with OnFindRecord and OnNextRecord), one trigger each on host (H*) and part (P*), Guard (host
//   OnOpenPage switches the part on; part OnAfterGetRecord), P5850 (the triggers of Base Application page 5850 and its part 5852),
//   HostAll, All. "Var" = the trigger changes a page variable that a control shows.
//   Result (first measured on BC 28.5): no trigger changes what SetSelectionFilter or GetRecord give. A SetRange in the part's
//               OnOpenPage shows in the filters of Copy(Rec). The part's OnAfterGetCurrRecord adds a find with '=' after the
//               open and after the filter. Cancel adds a find and the host's OnAfterGetRecord and OnAfterGetCurrRecord.
// BC versions: 27-29

table 76173 "LT SLT Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Doc; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; Cust; Integer) { DataClassification = SystemMetadata; }
        field(4; Kind; Code[1]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Doc, "Line No.") { Clustered = true; }
        key(Link; Cust) { }
    }
}

codeunit 79142 "LT SLT Data"
{
    procedure Fill()
    var
        Row: Record "ALT Universal";
        Line: Record "LT SLT Line";
        i: Integer;
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init();
            Row."Entry No." := i;
            Row.Insert();
        end;
        Add(1, 'S1', 1);
        Add(1, 'S1', 2);
        Add(1, 'S2', 1);
        Add(2, 'S9', 1);
    end;

    local procedure Add(Cust: Integer; DocNo: Code[20]; LineNo: Integer)
    var
        Line: Record "LT SLT Line";
    begin
        Line.Init();
        Line.Doc := DocNo;
        Line."Line No." := LineNo;
        Line.Cust := Cust;
        Line.Kind := 'S';
        Line.Insert();
    end;
}

// local object: the linked part of shape Plain; its set of triggers is what is measured
page 75774 "LT SLT Plain Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape Plain; its set of triggers is what is measured
page 75757 "LT SLT Plain Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT Plain Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79125 "LT SLT Plain Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT Plain Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT Plain Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT Plain Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT Plain Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT Plain Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT Plain Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Plain_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HInit; its set of triggers is what is measured
page 75775 "LT SLT HInit Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HInit; its set of triggers is what is measured
page 75758 "LT SLT HInit Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HInit Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('HInit');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79126 "LT SLT HInit Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HInit Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HInit Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HInit Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HInit Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HInit Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HInit Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HInit_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HOpen; its set of triggers is what is measured
page 75776 "LT SLT HOpen Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HOpen; its set of triggers is what is measured
page 75759 "LT SLT HOpen Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HOpen Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79127 "LT SLT HOpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HOpen Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HOpen Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HOpen Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HOpen Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HOpen Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HOpen Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpen_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HOpenRange; its set of triggers is what is measured
page 75777 "LT SLT HOpenRange Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HOpenRange; its set of triggers is what is measured
page 75760 "LT SLT HOpenRange Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HOpenRange Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
        Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79128 "LT SLT HOpenRange Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HOpenRange Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HOpenRange Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HOpenRange Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HOpenRange Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HOpenRange Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HOpenRange Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HOpenRange_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HAgr; its set of triggers is what is measured
page 75778 "LT SLT HAgr Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HAgr; its set of triggers is what is measured
page 75761 "LT SLT HAgr Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HAgr Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR ' + Format(Rec."Entry No."));
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79129 "LT SLT HAgr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HAgr Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HAgr Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HAgr Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HAgr Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HAgr Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HAgr Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', 'HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1 | HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1 | HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgr_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HAgrVar; its set of triggers is what is measured
page 75779 "LT SLT HAgrVar Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HAgrVar; its set of triggers is what is measured
page 75762 "LT SLT HAgrVar Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HAgrVar Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR ' + Format(Rec."Entry No."));
        HVar := HVar + 1;
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79130 "LT SLT HAgrVar Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HAgrVar Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HAgrVar Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HAgrVar Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HAgrVar Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HAgrVar Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HAgrVar Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', 'HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 2 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1 | HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 2 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1 | HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 2 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgrVar_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HR 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HAgcr; its set of triggers is what is measured
page 75780 "LT SLT HAgcr Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HAgcr; its set of triggers is what is measured
page 75763 "LT SLT HAgcr Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HAgcr Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC ' + Format(Rec."Entry No."));
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79131 "LT SLT HAgcr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HAgcr Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HAgcr Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HAgcr Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HAgcr Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HAgcr Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HAgcr Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', 'HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HAgcr_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape PInit; its set of triggers is what is measured
page 75781 "LT SLT PInit Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('PInit');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape PInit; its set of triggers is what is measured
page 75764 "LT SLT PInit Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT PInit Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79132 "LT SLT PInit Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT PInit Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT PInit Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT PInit Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT PInit Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT PInit Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT PInit Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PInit_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PInit | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape POpen; its set of triggers is what is measured
page 75782 "LT SLT POpen Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('POpen');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape POpen; its set of triggers is what is measured
page 75765 "LT SLT POpen Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT POpen Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79133 "LT SLT POpen Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT POpen Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT POpen Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT POpen Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT POpen Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT POpen Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT POpen Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpen_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape POpenRange; its set of triggers is what is measured
page 75783 "LT SLT POpenRange Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('POpen');
        Rec.SetRange("Line No.", 1, 9);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape POpenRange; its set of triggers is what is measured
page 75766 "LT SLT POpenRange Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT POpenRange Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79134 "LT SLT POpenRange Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT POpenRange Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT POpenRange Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT POpenRange Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT POpenRange Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT POpenRange Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT POpenRange Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9, Line No.: 1..9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9, Line No.: 1..9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9, Line No.: 1..9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2, Line No.: 1..9|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2, Line No.: 1..9|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2, Line No.: 1..9|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*, Line No.: 1..9|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*, Line No.: 1..9|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_POpenRange_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'POpen | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*, Line No.: 1..9|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape PAgr; its set of triggers is what is measured
page 75784 "LT SLT PAgr Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('PR ' + RowKey());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape PAgr; its set of triggers is what is measured
page 75767 "LT SLT PAgr Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT PAgr Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79135 "LT SLT PAgr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT PAgr Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT PAgr Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT PAgr Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT PAgr Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT PAgr Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT PAgr Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgr_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', 'PR 1/S1/1');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape PAgrVar; its set of triggers is what is measured
page 75785 "LT SLT PAgrVar Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('PR ' + RowKey());
        PVar := PVar + 1;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape PAgrVar; its set of triggers is what is measured
page 75768 "LT SLT PAgrVar Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT PAgrVar Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79136 "LT SLT PAgrVar Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT PAgrVar Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT PAgrVar Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT PAgrVar Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT PAgrVar Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT PAgrVar Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT PAgrVar Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 4 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 4 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 4 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 5 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 7 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 5 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 5 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 10 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgrVar_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', 'PR 1/S1/1');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 5 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape PAgcr; its set of triggers is what is measured
page 75786 "LT SLT PAgcr Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('PC ' + RowKey());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape PAgcr; its set of triggers is what is measured
page 75769 "LT SLT PAgcr Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT PAgcr Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79137 "LT SLT PAgcr Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT PAgcr Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT PAgcr Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT PAgcr Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT PAgcr Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT PAgcr Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT PAgcr Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1 | PC 0/S9/0 | PC 0/S9/0');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1 | PC 0/S9/0 | PC 0/S9/0');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1 | PC 0/S9/0 | PC 0/S9/0');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1 | PF= Yes 1/S2/1 | PC 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1 | PF= Yes 1/S2/1 | PC 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1 | PC 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1 | PF= Yes 1/S2/1 | PC 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_PAgcr_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PF= Yes 1/S1/1 | PC 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape Guard; its set of triggers is what is measured
page 75787 "LT SLT Guard Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('PR ' + RowKey());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('PF' + Which + ' off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure Initialize(NewGuard: Boolean)
    begin
        Guard := NewGuard;
        Log.Add('PGuard ' + Format(NewGuard));
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
        Guard: Boolean;
}

// local object: the lookup host of shape Guard; its set of triggers is what is measured
page 75770 "LT SLT Guard Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT Guard Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
        CurrPage.Lines.Page.Initialize(true);
        Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79138 "LT SLT Guard Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT Guard Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT Guard Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT Guard Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT Guard Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT Guard Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT Guard Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 0 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_Guard_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HOpen | PGuard Yes | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', 'PR 1/S1/1');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 0 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape P5850; its set of triggers is what is measured
page 75788 "LT SLT P5850 Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('POpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('PR ' + RowKey());
        PVar := PVar + 1;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('PF' + Which + ' off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure Initialize(NewGuard: Boolean)
    begin
        Guard := NewGuard;
        Log.Add('PGuard ' + Format(NewGuard));
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
        Guard: Boolean;
}

// local object: the lookup host of shape P5850; its set of triggers is what is measured
page 75771 "LT SLT P5850 Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT P5850 Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('HInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
        CurrPage.Lines.Page.Initialize(true);
        Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR ' + Format(Rec."Entry No."));
        HVar := HVar + 1;
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79139 "LT SLT P5850 Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT P5850 Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT P5850 Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT P5850 Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT P5850 Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT P5850 Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT P5850 Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 4 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', 'HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 2 part 4 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 4 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 5 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1 | HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 2 part 7 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 5 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 5 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | HR 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 2 part 10 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_P5850_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | PGuard Yes | POpen | HR 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', 'PR 1/S1/1');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 5 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape HostAll; its set of triggers is what is measured
page 75789 "LT SLT HostAll Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape HostAll; its set of triggers is what is measured
page 75772 "LT SLT HostAll Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT HostAll Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('HInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
        Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR ' + Format(Rec."Entry No."));
        HVar := HVar + 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC ' + Format(Rec."Entry No."));
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79140 "LT SLT HostAll Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT HostAll Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT HostAll Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT HostAll Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT HostAll Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT HostAll Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT HostAll Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('close ok', 'HR 1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 2 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 0 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S2/1 | HR 1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 2 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('close ok', 'PF= Yes 1/S1/1 | HR 1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 2 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_HostAll_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | HOpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1 | PN-1=0 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PN1=1 1/S1/2 | PN1=1 1/S2/1 | PN1=0 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 0 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}

// local object: the linked part of shape All; its set of triggers is what is measured
page 75794 "LT SLT All Part"
{
    PageType = ListPart;
    SourceTable = "LT SLT Line";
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
                field(PVarCtl; PVar) { ApplicationArea = All; Caption = 'Part Var'; }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('PInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('POpen');
        Rec.SetRange("Line No.", 1, 9);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('PR ' + RowKey());
        PVar := PVar + 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('PC ' + RowKey());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('PF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('PN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    procedure GetSelected(): Text
    var
        Sel: Record "LT SLT Line";
        Fresh: Record "LT SLT Line";
        Result: Text;
    begin
        Sel.Copy(Rec);
        Result := 'copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Sel);
        Result += ' # selection on copy ' + Describe(Sel);
        CurrPage.SetSelectionFilter(Fresh);
        Result += ' # selection ' + Describe(Fresh);
        exit(Result);
    end;

    procedure GetVar(): Integer
    begin
        exit(PVar);
    end;

    local procedure Describe(var Sel: Record "LT SLT Line"): Text
    var
        Result: Text;
    begin
        Result := Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.") + '|' + Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|first ' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        PVar: Integer;
}

// local object: the lookup host of shape All; its set of triggers is what is measured
page 75773 "LT SLT All Host"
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
                field(HVarCtl; HVar) { ApplicationArea = All; Caption = 'Host Var'; Editable = false; }
            }
            part(Lines; "LT SLT All Part")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('HInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
        Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HR ' + Format(Rec."Entry No."));
        HVar := HVar + 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('HC ' + Format(Rec."Entry No."));
    end;

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.GetSelected());
    end;

    procedure VarText(): Text
    var
        Line: Record "LT SLT Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit('host ' + Format(HVar) + ' part ' + Format(CurrPage.Lines.Page.GetVar()) + ' getrecord ' + Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        HVar: Integer;
}

codeunit 79141 "LT SLT All Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Filter: Text;
        CloseBy: Text;
        Names: List of [Text];
        Values: List of [Text];

    local procedure Note(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    local procedure StepDone(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Note(Step + ' ok', Log.Take())
        else
            Note(Step + ' error', GetLastErrorText() + ' # ' + Log.Take());
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "LT SLT All Host")
    begin
        Note('log open', Log.Take());
        StepDone('filter', TryFilter(Host));
        if CloseBy <> 'End' then
            StepDone('close', TryClose(Host));
    end;

    [TryFunction]
    local procedure TryFilter(var Host: TestPage "LT SLT All Host")
    begin
        Host.Lines.Filter.SetFilter(Doc, Filter);
    end;

    [TryFunction]
    local procedure TryClose(var Host: TestPage "LT SLT All Host")
    begin
        if CloseBy = 'OK' then
            Host.OK().Invoke()
        else
            Host.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryRun(var Host: Page "LT SLT All Host"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel(var Host: Page "LT SLT All Host"; var SelText: Text; var VarText: Text)
    begin
        SelText := Host.SelText();
        VarText := Host.VarText();
    end;

    local procedure Run(NewFilter: Text; NewClose: Text; var Observer: Codeunit "Probe Observer")
    var
        Data: Codeunit "LT SLT Data";
        Row: Record "ALT Universal";
        Host: Page "LT SLT All Host";
        Result: Action;
        SelText: Text;
        VarText: Text;
        Ok: Boolean;
        i: Integer;
    begin
        Data.Fill();
        Log.Reset();
        Log.SetSeparator(' | ', true);
        Filter := NewFilter;
        CloseBy := NewClose;
        Clear(Names);
        Clear(Values);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Ok := TryRun(Host, Result);
        Observer.Observe('run ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('run');
        ClearLastError();
        Observer.Observe('result', Format(Result));
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
        Observer.Observe('log after close', Log.Take());
        Ok := TrySel(Host, SelText, VarText);
        Observer.Observe('selection ok', Format(Ok));
        if not Ok then
            Observer.ObserveError('selection');
        ClearLastError();
        Observer.Observe('selection', SelText);
        Observer.Observe('vars', VarText);
        Observer.Observe('log selection', Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_NoRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1 | PC 0/S9/0 | PC 0/S9/0');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9, Line No.: 1..9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 6 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_NoRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1 | PC 0/S9/0 | PC 0/S9/0');
        Observer.Expect('close ok', 'HR 1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9, Line No.: 1..9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 2 part 6 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_NoRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S9', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- No 1/S1/1 | PC 0/S9/0 | PC 0/S9/0');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 0/S9/0|0|Doc: S9, Line No.: 1..9 # selection on copy 0/S9/0|0|Doc: S9, Line No.: 0 # selection 0//0|0|Doc: S9, Line No.: 0');
        Observer.Expect('vars', 'host 1 part 6 getrecord 0/S9/0');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_OneRow_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1 | PC 1/S2/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2, Line No.: 1..9|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 9 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_OneRow_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1 | PC 1/S2/1');
        Observer.Expect('close ok', 'PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1 | PC 1/S2/1 | HR 1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2, Line No.: 1..9|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 2 part 11 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_OneRow_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S2', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S2/1 | PF= Yes 1/S2/1 | PR 1/S2/1 | PC 1/S2/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S2/1|1|Doc: S2, Line No.: 1..9|first 1/S2/1 # selection on copy 1/S2/1|1|Doc: S2, Line No.: 1|first 1/S2/1 # selection 0//0|1|Doc: S2, Line No.: 1|first 1/S2/1');
        Observer.Expect('vars', 'host 1 part 9 getrecord 1/S2/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_AllRows_OK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'OK', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupOK');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('close ok', '');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*, Line No.: 1..9|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 12 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_AllRows_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'Cancel', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('close ok', 'PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1 | HR 1 | HC 1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*, Line No.: 1..9|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 2 part 14 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Page_SetSelectionFilter_Trg_All_AllRows_End()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('S*', 'End', Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('result', 'LookupCancel');
        Observer.Expect('log open', 'HInit | PInit | HOpen | POpen | HR 1 | HC 1 | PF=>< Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PN-1=0 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('filter ok', 'PF- Yes 1/S1/1 | PR 1/S1/1 | PN1=1 1/S1/2 | PR 1/S1/2 | PN1=1 1/S2/1 | PR 1/S2/1 | PN1=0 1/S2/1 | PR 1/S1/1 | PR 1/S1/1 | PF= Yes 1/S1/1 | PR 1/S1/1 | PC 1/S1/1');
        Observer.Expect('log after close', '');
        Observer.Expect('selection ok', 'Yes');
        Observer.Expect('selection', 'copy 1/S1/1|3|Doc: S*, Line No.: 1..9|first 1/S1/1 # selection on copy 1/S1/1|1|Doc: S1, Line No.: 1|first 1/S1/1 # selection 0//0|1|Doc: S1, Line No.: 1|first 1/S1/1');
        Observer.Expect('vars', 'host 1 part 12 getrecord 1/S1/1');
        Observer.Expect('log selection', '');
        Observer.Verify();
    end;
}
