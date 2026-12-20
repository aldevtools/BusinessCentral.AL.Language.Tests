// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96719..96748
// local object: a filter or a sorting set on xRec by name inside a procedure that got xRec as a var parameter, then handed on by the parameter name
// Probe (al-runner issue 10290): in the Insert, Delete, Modify and Rename trigger of the table (T) or of a table extension (EB: before, EA: after the table trigger body) a procedure gets xRec as a var parameter. It
//  sets a filter (F), a sorting (K) or a clear (C) on xRec by the name xRec, then hands the parameter on to a sink (Cf, PgRun, PgMod, RpSt, RpRun, XpSt, Url: see the sink procedures). Each cell logs filters, key and
//  values at the sink.
// Cells: name = <statement>_<host>_<step><sink>. Statement: Ins, Del, Mod, Ren (Insert, Delete, Modify, Rename). Host: T (table trigger), EB or EA
//  (extension trigger before or after the table trigger body). Step on xRec by the name xRec: F = SetRange(V, 'bee'), K = SetCurrentKey(V) and Ascending(false),
//  C = nothing (control, host T only). Sink: Cf = CopyFilters to a second record, PgRun = Page.Run, PgMod = Page.RunModal, RpSt = report SetTableView, RpRun = Report.Run,
//  XpSt = xmlport SetTableView, Url = GetUrl. 196 cells: 4 statements x (T with 3 steps + EB and EA with 2 steps) x 7 sinks.
// Result (measured, identical on 27.5, 28.5 and 29.0): the Expect line of a cell is the log in call order (E.BI, T.I, E.AI and so on for the host trigger lines, the
//  sink lines, and out = xRec and Rec after the call). In every cell the parameter the sink receives carries what the procedure set on xRec by name: after F the
//  filter V: bee with key K ascending, after K no filter with key V descending, after C no filter with key K ascending. The cells of PgRun and PgMod give the same log,
//  and so do RpSt and RpRun, for the same statement, host and step (56 pairs); every other sink gives its own log.
// Not measured: a filter or key on a field other than V; SetFilter, Reset or Copy on xRec; a second filter or key before the sink; sinks other than the seven
//  above; xRec handed on by value; a subscriber codeunit as the host; a nested statement on a second variable (see XRecNestedInsertTests.Codeunit.al).
// BC versions: 27, 28, 29

table 96719 "XWN Tbl"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
        key(ByV; V) { }
    }

    var
        Log: Codeunit "XWN Log";

    trigger OnInsert()
    begin
        Log.Add('T.I x=' + xRec.K + ',' + xRec.V + ' r=' + K + ',' + V);
        Go(xRec, 'T.I');
    end;

    trigger OnDelete()
    begin
        Log.Add('T.D x=' + xRec.K + ',' + xRec.V + ' r=' + K + ',' + V);
        Go(xRec, 'T.D');
    end;

    trigger OnModify()
    begin
        Log.Add('T.M x=' + xRec.K + ',' + xRec.V + ' r=' + K + ',' + V);
        Go(xRec, 'T.M');
    end;

    trigger OnRename()
    begin
        Log.Add('T.R x=' + xRec.K + ',' + xRec.V + ' r=' + K + ',' + V);
        Go(xRec, 'T.R');
    end;

    procedure Go(var X: Record "XWN Tbl"; Pos: Text)
    begin
        if Log.Pos() <> Pos then
            exit;
        case Log.Route() of
            'FCf':
                PFCf(X);
            'KCf':
                PKCf(X);
            'CCf':
                PCCf(X);
            'FPgRun':
                PFPgRun(X);
            'KPgRun':
                PKPgRun(X);
            'CPgRun':
                PCPgRun(X);
            'FPgMod':
                PFPgMod(X);
            'KPgMod':
                PKPgMod(X);
            'CPgMod':
                PCPgMod(X);
            'FRpSt':
                PFRpSt(X);
            'KRpSt':
                PKRpSt(X);
            'CRpSt':
                PCRpSt(X);
            'FRpRun':
                PFRpRun(X);
            'KRpRun':
                PKRpRun(X);
            'CRpRun':
                PCRpRun(X);
            'FXpSt':
                PFXpSt(X);
            'KXpSt':
                PKXpSt(X);
            'CXpSt':
                PCXpSt(X);
            'FUrl':
                PFUrl(X);
            'KUrl':
                PKUrl(X);
            'CUrl':
                PCUrl(X);
        end;
        Log.Add('out x=' + xRec.K + ',' + xRec.V + ' r=' + K + ',' + V);
    end;

    procedure PFCf(var X: Record "XWN Tbl")
    var
        Row: Record "XWN Tbl";
    begin
        xRec.SetRange(V, 'bee');
        Row.CopyFilters(X);
        Log.Add('cf ' + Row.GetFilters() + ' k=' + Row.CurrentKey() + ' asc=' + Format(Row.Ascending()) + ' n=' + Format(Row.Count()));
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PFPgRun(var X: Record "XWN Tbl")
    begin
        xRec.SetRange(V, 'bee');
        Page.Run(Page::"XWN List", X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PFPgMod(var X: Record "XWN Tbl")
    begin
        xRec.SetRange(V, 'bee');
        Page.RunModal(Page::"XWN List", X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PFRpSt(var X: Record "XWN Tbl")
    var
        Rp: Report "XWN Rep";
    begin
        xRec.SetRange(V, 'bee');
        Rp.SetTableView(X);
        Rp.UseRequestPage(false);
        Rp.Run();
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PFRpRun(var X: Record "XWN Tbl")
    begin
        xRec.SetRange(V, 'bee');
        Report.Run(Report::"XWN Rep", false, false, X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PFXpSt(var X: Record "XWN Tbl")
    var
        Xp: XmlPort "XWN Xp";
        Tmp: Record "XWN Blob" temporary;
        OutS: OutStream;
    begin
        xRec.SetRange(V, 'bee');
        Tmp.Data.CreateOutStream(OutS);
        Xp.SetTableView(X);
        Xp.SetDestination(OutS);
        Xp.Export();
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PFUrl(var X: Record "XWN Tbl")
    var
        Url: Text;
    begin
        xRec.SetRange(V, 'bee');
        Url := GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"XWN List", X);
        Url := CopyStr(Url, StrPos(Url, 'page='));
        Log.Add('url ' + CopyStr(Url, StrPos(Url, '&')));
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKCf(var X: Record "XWN Tbl")
    var
        Row: Record "XWN Tbl";
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Row.CopyFilters(X);
        Log.Add('cf ' + Row.GetFilters() + ' k=' + Row.CurrentKey() + ' asc=' + Format(Row.Ascending()) + ' n=' + Format(Row.Count()));
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKPgRun(var X: Record "XWN Tbl")
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Page.Run(Page::"XWN List", X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKPgMod(var X: Record "XWN Tbl")
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Page.RunModal(Page::"XWN List", X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKRpSt(var X: Record "XWN Tbl")
    var
        Rp: Report "XWN Rep";
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Rp.SetTableView(X);
        Rp.UseRequestPage(false);
        Rp.Run();
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKRpRun(var X: Record "XWN Tbl")
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Report.Run(Report::"XWN Rep", false, false, X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKXpSt(var X: Record "XWN Tbl")
    var
        Xp: XmlPort "XWN Xp";
        Tmp: Record "XWN Blob" temporary;
        OutS: OutStream;
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Tmp.Data.CreateOutStream(OutS);
        Xp.SetTableView(X);
        Xp.SetDestination(OutS);
        Xp.Export();
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PKUrl(var X: Record "XWN Tbl")
    var
        Url: Text;
    begin
        xRec.SetCurrentKey(V);
        xRec.Ascending(false);
        Url := GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"XWN List", X);
        Url := CopyStr(Url, StrPos(Url, 'page='));
        Log.Add('url ' + CopyStr(Url, StrPos(Url, '&')));
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCCf(var X: Record "XWN Tbl")
    var
        Row: Record "XWN Tbl";
    begin
        Row.CopyFilters(X);
        Log.Add('cf ' + Row.GetFilters() + ' k=' + Row.CurrentKey() + ' asc=' + Format(Row.Ascending()) + ' n=' + Format(Row.Count()));
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCPgRun(var X: Record "XWN Tbl")
    begin
        Page.Run(Page::"XWN List", X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCPgMod(var X: Record "XWN Tbl")
    begin
        Page.RunModal(Page::"XWN List", X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCRpSt(var X: Record "XWN Tbl")
    var
        Rp: Report "XWN Rep";
    begin
        Rp.SetTableView(X);
        Rp.UseRequestPage(false);
        Rp.Run();
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCRpRun(var X: Record "XWN Tbl")
    begin
        Report.Run(Report::"XWN Rep", false, false, X);
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCXpSt(var X: Record "XWN Tbl")
    var
        Xp: XmlPort "XWN Xp";
        Tmp: Record "XWN Blob" temporary;
        OutS: OutStream;
    begin
        Tmp.Data.CreateOutStream(OutS);
        Xp.SetTableView(X);
        Xp.SetDestination(OutS);
        Xp.Export();
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;

    procedure PCUrl(var X: Record "XWN Tbl")
    var
        Url: Text;
    begin
        Url := GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"XWN List", X);
        Url := CopyStr(Url, StrPos(Url, 'page='));
        Log.Add('url ' + CopyStr(Url, StrPos(Url, '&')));
        Log.Add('x ' + X.GetFilters() + ' k=' + X.CurrentKey() + ' asc=' + Format(X.Ascending()));
    end;
}

table 96736 "XWN Blob"
{
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

tableextension 96737 "XWN Tbl Ext" extends "XWN Tbl"
{
    var
        Log: Codeunit "XWN Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('E.BI x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.BI');
    end;

    trigger OnAfterInsert()
    begin
        Log.Add('E.AI x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.AI');
    end;

    trigger OnBeforeDelete()
    begin
        Log.Add('E.BD x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.BD');
    end;

    trigger OnAfterDelete()
    begin
        Log.Add('E.AD x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.AD');
    end;

    trigger OnBeforeModify()
    begin
        Log.Add('E.BM x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.BM');
    end;

    trigger OnAfterModify()
    begin
        Log.Add('E.AM x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.AM');
    end;

    trigger OnBeforeRename()
    begin
        Log.Add('E.BR x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.BR');
    end;

    trigger OnAfterRename()
    begin
        Log.Add('E.AR x=' + xRec.K + ',' + xRec.V + ' r=' + Rec.K + ',' + Rec.V);
        Rec.Go(xRec, 'E.AR');
    end;
}

codeunit 96738 "XWN Log"
{
    SingleInstance = true;

    var
        PosV: Text;
        RouteV: Text;
        Lines: Text;

    procedure Reset(NewPos: Text; NewRoute: Text)
    begin
        PosV := NewPos;
        RouteV := NewRoute;
        Lines := '';
    end;

    procedure Pos(): Text
    begin
        exit(PosV);
    end;

    procedure Route(): Text
    begin
        exit(RouteV);
    end;

    procedure Add(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ; ';
        Lines += Line;
    end;

    procedure Dump(): Text
    begin
        exit(Lines);
    end;
}

page 96739 "XWN List"
{
    PageType = List;
    SourceTable = "XWN Tbl";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(V; Rec.V) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "XWN Log";

    trigger OnOpenPage()
    begin
        Log.Add('op [' + Rec.GetFilters() + '] k=' + Rec.CurrentKey() + ' asc=' + Format(Rec.Ascending()));
    end;
}

report 96740 "XWN Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Tbl; "XWN Tbl")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('rp [' + Tbl.GetFilters() + '] k=' + Tbl.CurrentKey() + ' asc=' + Format(Tbl.Ascending()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('rp row ' + Tbl.K);
            end;
        }
    }

    var
        Log: Codeunit "XWN Log";
}

xmlport 96746 "XWN Xp"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Tbl; "XWN Tbl")
            {
                fieldelement(K; Tbl.K) { }

                trigger OnPreXmlItem()
                begin
                    Log.Add('xp [' + Tbl.GetFilters() + '] k=' + Tbl.CurrentKey() + ' asc=' + Format(Tbl.Ascending()));
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('xp row ' + Tbl.K);
                end;
            }
        }
    }

    var
        Log: Codeunit "XWN Log";
}

// The tests use this codeunit only, so the single instance log has no test codeunit of its own.
codeunit 96747 "XWN Runner"
{
    var
        Log: Codeunit "XWN Log";

    procedure Run(Op: Integer; Pos: Text; Route: Text)
    var
        R: Record "XWN Tbl";
    begin
        R.Reset();
        R.DeleteAll(false);
        R.Init();
        R.K := 'OLD';
        R.V := 'sto';
        R.Insert(false);
        R.Init();
        R.K := 'B';
        R.V := 'bee';
        R.Insert(false);
        Log.Reset(Pos, Route);
        case Op of
            1:
                begin
                    R.Init();
                    R.K := 'NEW';
                    R.V := 'buf';
                    R.Insert(true);
                end;
            2:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Delete(true);
                end;
            3:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Modify(true);
                end;
            4:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Rename('REN');
                end;
        end;
    end;

    procedure Dump(): Text
    begin
        exit(Log.Dump());
    end;
}

codeunit 96748 "XWN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Runner: Codeunit "XWN Runner";
        Log: Codeunit "XWN Log";

    [Test]
    procedure Ins_T_FCf()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_FCf()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_FCf()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FCf()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_FCf()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_FCf()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FCf()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_FCf()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_FCf()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FCf()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_FCf()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_FCf()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; cf V: bee k=K asc=Yes n=1 ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_KCf()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_KCf()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_KCf()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; cf  k=K asc=Yes n=3 ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_KCf()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_KCf()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_KCf()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=1 ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_KCf()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_KCf()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_KCf()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_KCf()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_KCf()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_KCf()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Cf carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; cf  k=K asc=Yes n=2 ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CCf()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Cf carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; cf  k=K asc=Yes n=2 ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CCf()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Cf carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CCf()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Cf carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; cf  k=K asc=Yes n=2 ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CCf()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Cf carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CCf');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; cf  k=K asc=Yes n=2 ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_T_FPgRun()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_EB_FPgRun()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_EA_FPgRun()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_T_FPgRun()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_EB_FPgRun()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_EA_FPgRun()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_T_FPgRun()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_EB_FPgRun()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_EA_FPgRun()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_T_FPgRun()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_EB_FPgRun()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_EA_FPgRun()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_T_KPgRun()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_EB_KPgRun()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_EA_KPgRun()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row NEW ; row B ; row  ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_T_KPgRun()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_EB_KPgRun()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_EA_KPgRun()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_T_KPgRun()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_EB_KPgRun()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_EA_KPgRun()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_T_KPgRun()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_EB_KPgRun()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_EA_KPgRun()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op [] k=V asc=No ; handler rows ; row REN ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ins_T_CPgRun()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Del_T_CPgRun()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Mod_T_CPgRun()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH')]
    procedure Ren_T_CPgRun()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CPgRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_T_FPgMod()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_EB_FPgMod()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_EA_FPgMod()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_T_FPgMod()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_EB_FPgMod()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_EA_FPgMod()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_T_FPgMod()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_EB_FPgMod()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_EA_FPgMod()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_T_FPgMod()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_EB_FPgMod()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_EA_FPgMod()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op [V: bee] k=K asc=Yes ; handler rows ; row B ; row  ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_T_KPgMod()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_EB_KPgMod()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_EA_KPgMod()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row NEW ; row B ; row  ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_T_KPgMod()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_EB_KPgMod()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_EA_KPgMod()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_T_KPgMod()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_EB_KPgMod()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_EA_KPgMod()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_T_KPgMod()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_EB_KPgMod()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op [] k=V asc=No ; handler rows ; row OLD ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_EA_KPgMod()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink PgMod carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op [] k=V asc=No ; handler rows ; row REN ; row B ; row  ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ins_T_CPgMod()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgMod carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Del_T_CPgMod()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgMod carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Mod_T_CPgMod()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgMod carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MPH')]
    procedure Ren_T_CPgMod()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink PgMod carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CPgMod');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op [] k=K asc=Yes ; handler rows ; row B ; row OLD ; row  ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_FRpSt()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_FRpSt()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_FRpSt()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FRpSt()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_FRpSt()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_FRpSt()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FRpSt()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_FRpSt()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_FRpSt()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FRpSt()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_FRpSt()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_FRpSt()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_KRpSt()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_KRpSt()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_KRpSt()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; rp [] k=V asc=No ; rp row OLD ; rp row NEW ; rp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_KRpSt()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_KRpSt()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_KRpSt()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_KRpSt()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_KRpSt()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_KRpSt()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_KRpSt()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_KRpSt()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_KRpSt()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; rp [] k=V asc=No ; rp row REN ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CRpSt()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CRpSt()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CRpSt()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CRpSt()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CRpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_FRpRun()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_FRpRun()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_FRpRun()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FRpRun()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_FRpRun()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_FRpRun()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FRpRun()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_FRpRun()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_FRpRun()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FRpRun()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_FRpRun()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_FRpRun()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; rp [V: bee] k=K asc=Yes ; rp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_KRpRun()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_KRpRun()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_KRpRun()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; rp [] k=V asc=No ; rp row OLD ; rp row NEW ; rp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_KRpRun()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_KRpRun()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_KRpRun()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_KRpRun()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_KRpRun()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_KRpRun()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_KRpRun()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_KRpRun()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; rp [] k=V asc=No ; rp row OLD ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_KRpRun()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink RpRun carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; rp [] k=V asc=No ; rp row REN ; rp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CRpRun()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CRpRun()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CRpRun()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CRpRun()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink RpRun carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CRpRun');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; rp [] k=K asc=Yes ; rp row B ; rp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_FXpSt()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_FXpSt()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_FXpSt()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FXpSt()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_FXpSt()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_FXpSt()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FXpSt()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_FXpSt()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_FXpSt()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FXpSt()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_FXpSt()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_FXpSt()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; xp [V: bee] k=K asc=Yes ; xp row B ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_KXpSt()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_KXpSt()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_KXpSt()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; xp [] k=V asc=No ; xp row OLD ; xp row NEW ; xp row B ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_KXpSt()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_KXpSt()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_KXpSt()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; xp [] k=V asc=No ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_KXpSt()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_KXpSt()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_KXpSt()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_KXpSt()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_KXpSt()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; xp [] k=V asc=No ; xp row OLD ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_KXpSt()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink XpSt carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; xp [] k=V asc=No ; xp row REN ; xp row B ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CXpSt()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink XpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; xp [] k=K asc=Yes ; xp row B ; xp row OLD ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CXpSt()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink XpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; xp [] k=K asc=Yes ; xp row B ; xp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CXpSt()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink XpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; xp [] k=K asc=Yes ; xp row B ; xp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CXpSt()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink XpSt carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CXpSt');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; xp [] k=K asc=Yes ; xp row B ; xp row OLD ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_FUrl()
    // CLAIM: Insert in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_FUrl()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_FUrl()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x V: bee k=K asc=Yes ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FUrl()
    // CLAIM: Delete in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_FUrl()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_FUrl()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FUrl()
    // CLAIM: Modify in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_FUrl()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_FUrl()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FUrl()
    // CLAIM: Rename in the table trigger: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_FUrl()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_FUrl()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a filter set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'FUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x V: bee k=K asc=Yes ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_KUrl()
    // CLAIM: Insert in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_KUrl()
    // CLAIM: Insert in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.BI', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_KUrl()
    // CLAIM: Insert in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'E.AI', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x  k=V asc=No ; out x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_KUrl()
    // CLAIM: Delete in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_KUrl()
    // CLAIM: Delete in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.BD', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_KUrl()
    // CLAIM: Delete in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'E.AD', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_KUrl()
    // CLAIM: Modify in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_KUrl()
    // CLAIM: Modify in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.BM', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_KUrl()
    // CLAIM: Modify in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'E.AM', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_KUrl()
    // CLAIM: Rename in the table trigger: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_KUrl()
    // CLAIM: Rename in the extension trigger before the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.BR', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_KUrl()
    // CLAIM: Rename in the extension trigger after the table trigger body: with a key and a descending order set on xRec by name the parameter xRec handed to the sink Url carries it; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'E.AR', 'KUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=V asc=No ; out x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CUrl()
    // CLAIM: Insert in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Url carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(1, 'T.I', 'CUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; url &bookmark=17%3bz3kBAAJ7%2f04ARQBX ; x  k=K asc=Yes ; out x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CUrl()
    // CLAIM: Delete in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Url carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(2, 'T.D', 'CUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CUrl()
    // CLAIM: Modify in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Url carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(3, 'T.M', 'CUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=K asc=Yes ; out x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CUrl()
    // CLAIM: Rename in the table trigger: with nothing set on xRec (control) the parameter xRec handed to the sink Url carries no filter and key K ascending; the Expect line is the log of the trigger lines, the sink and xRec/Rec after the call
    begin
        Runner.Run(4, 'T.R', 'CUrl');
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; url &bookmark=17%3bz3kBAAJ7%2f08ATABE ; x  k=K asc=Yes ; out x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [PageHandler]
    procedure PH(var P: TestPage "XWN List")
    begin
        Log.Add('handler rows');
        if P.First() then
            repeat
                Log.Add('row ' + P.K.Value());
            until not P.Next();
    end;

    [ModalPageHandler]
    procedure MPH(var P: TestPage "XWN List")
    begin
        Log.Add('handler rows');
        if P.First() then
            repeat
                Log.Add('row ' + P.K.Value());
            until not P.Next();
    end;
}
