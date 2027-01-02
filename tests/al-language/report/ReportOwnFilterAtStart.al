// Where a filter that a report's own code set on a data item is gone, and what a run of a report variable starts from.
// Modes: P the request page's OnInit, I OnInitReport, C a procedure the caller calls, G the same in filter group 2, N none.
// The log: s[] filters after the caller's procedure, H[] the request page's filter, r[] OnPreReport's filters of both
// data items, then one entry per row (digits from Row, letters from Viewed), l[] filters read after the run.
table 95480 "RFS Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}
codeunit 95486 "RFS Log"
{
    SingleInstance = true;
    var
        Entries: TextBuilder;
        CurrMode: Text;
        IsInside: Boolean;
    procedure Start(NewMode: Text; NewInside: Boolean)
    begin
        Entries.Clear();
        CurrMode := NewMode;
        IsInside := NewInside;
    end;
    procedure Mode(): Text
    begin
        exit(CurrMode);
    end;
    procedure Inside(): Boolean
    begin
        exit(IsInside);
    end;
    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
    end;
    procedure Take(): Text
    begin
        exit(Entries.ToText());
    end;
}

report 95480 "RFS Out"
{
    UsageCategory = None;
    
    dataset
    {
        dataitem(Row; "RFS Row")
        {
            RequestFilterFields = Id;
            column(Id_Row; Id) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add(Format(Id));
            end;
        }
        dataitem(Viewed; "RFS Row")
        {
            DataItemTableView = where(Id = filter(1 .. 2));
            column(Id_Viewed; Id) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add(CopyStr('abc', Id, 1));
            end;
        }
    }
    requestpage
    {
        
        trigger OnInit()
        begin
            if Log.Mode() = 'P' then
                Row.SetRange(Id, 2);
        end;
    }
    trigger OnInitReport()
    begin
        if Log.Mode() = 'I' then
            Row.SetRange(Id, 2);
    end;
    trigger OnPreReport()
    begin
        Log.Add('r[' + Row.GetFilters() + ';' + Viewed.GetFilters() + ']');
        if Log.Mode() = 'B' then
            Row.SetRange(Id, 2);
    end;
    procedure Look()
    begin
        Log.Add('l[' + Row.GetFilters() + ']');
    end;
    procedure SetIt()
    begin
        case Log.Mode() of
            'C':
                Row.SetRange(Id, 2);
            'D':
                Row.Ascending(false);
            'M':
                begin
                    Row.Get(2);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'V':
                Viewed.SetRange(Id, 2);
            'W':
                begin
                    Viewed.FilterGroup(2);
                    Viewed.SetRange(Id, 2);
                    Viewed.FilterGroup(0);
                end;
            'G':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 2);
                    Row.FilterGroup(0);
                end;
        end;
        Log.Add('s[' + Row.GetFilters() + ']');
    end;
    var
        Log: Codeunit "RFS Log";
}

report 95481 "RFS Proc"
{
    UsageCategory = None;
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RFS Row")
        {
            RequestFilterFields = Id;
            column(Id_Row; Id) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add(Format(Id));
            end;
        }
        dataitem(Viewed; "RFS Row")
        {
            DataItemTableView = where(Id = filter(1 .. 2));
            column(Id_Viewed; Id) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add(CopyStr('abc', Id, 1));
            end;
        }
    }
    requestpage
    {
        
        trigger OnInit()
        begin
            if Log.Mode() = 'P' then
                Row.SetRange(Id, 2);
        end;
    }
    trigger OnInitReport()
    begin
        if Log.Mode() = 'I' then
            Row.SetRange(Id, 2);
    end;
    trigger OnPreReport()
    begin
        Log.Add('r[' + Row.GetFilters() + ';' + Viewed.GetFilters() + ']');
        if Log.Mode() = 'B' then
            Row.SetRange(Id, 2);
    end;
    procedure Look()
    begin
        Log.Add('l[' + Row.GetFilters() + ']');
    end;
    procedure SetIt()
    begin
        case Log.Mode() of
            'C':
                Row.SetRange(Id, 2);
            'D':
                Row.Ascending(false);
            'M':
                begin
                    Row.Get(2);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'V':
                Viewed.SetRange(Id, 2);
            'W':
                begin
                    Viewed.FilterGroup(2);
                    Viewed.SetRange(Id, 2);
                    Viewed.FilterGroup(0);
                end;
            'G':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 2);
                    Row.FilterGroup(0);
                end;
        end;
        Log.Add('s[' + Row.GetFilters() + ']');
    end;
    var
        Log: Codeunit "RFS Log";
}

report 95482 "RFS Kept"
{
    UsageCategory = None;
    
    dataset
    {
        dataitem(Row; "RFS Row")
        {
            RequestFilterFields = Id;
            column(Id_Row; Id) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add(Format(Id));
            end;
        }
        dataitem(Viewed; "RFS Row")
        {
            DataItemTableView = where(Id = filter(1 .. 2));
            column(Id_Viewed; Id) { }
            trigger OnAfterGetRecord()
            begin
                Log.Add(CopyStr('abc', Id, 1));
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        trigger OnInit()
        begin
            if Log.Mode() = 'P' then
                Row.SetRange(Id, 2);
        end;
    }
    trigger OnInitReport()
    begin
        if Log.Mode() = 'I' then
            Row.SetRange(Id, 2);
    end;
    trigger OnPreReport()
    begin
        Log.Add('r[' + Row.GetFilters() + ';' + Viewed.GetFilters() + ']');
        if Log.Mode() = 'B' then
            Row.SetRange(Id, 2);
    end;
    procedure Look()
    begin
        Log.Add('l[' + Row.GetFilters() + ']');
    end;
    procedure SetIt()
    begin
        case Log.Mode() of
            'C':
                Row.SetRange(Id, 2);
            'D':
                Row.Ascending(false);
            'M':
                begin
                    Row.Get(2);
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'V':
                Viewed.SetRange(Id, 2);
            'W':
                begin
                    Viewed.FilterGroup(2);
                    Viewed.SetRange(Id, 2);
                    Viewed.FilterGroup(0);
                end;
            'G':
                begin
                    Row.FilterGroup(2);
                    Row.SetRange(Id, 2);
                    Row.FilterGroup(0);
                end;
        end;
        Log.Add('s[' + Row.GetFilters() + ']');
    end;
    var
        Log: Codeunit "RFS Log";
}

codeunit 95487 "RFS Start Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RFS Log";

    [Test]
    procedure SaveAs_N_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_N_SaveAs_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_N_SaveAs_Rec()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Ref.GetTable(Rec); Report.SaveAs(Report::"RFS Out", '', ReportFormat::Xml, Target, Ref);
        Assert.AreEqual('r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_P_SaveAs_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_P_SaveAs_Rec()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Ref.GetTable(Rec); Report.SaveAs(Report::"RFS Out", '', ReportFormat::Xml, Target, Ref);
        Assert.AreEqual('r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_I_SaveAs_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_I_SaveAs_Rec()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Ref.GetTable(Rec); Report.SaveAs(Report::"RFS Out", '', ReportFormat::Xml, Target, Ref);
        Assert.AreEqual('r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_N_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.RunModal();
        Assert.AreEqual('hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_N_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[]hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_N_Rec()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.RunModal(Report::"RFS Out", true, false, Rec);
        Assert.AreEqual('hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_P_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.RunModal();
        Assert.AreEqual('hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_P_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_P_Rec()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.RunModal(Report::"RFS Out", true, false, Rec);
        Assert.AreEqual('hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_I_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.RunModal();
        Assert.AreEqual('hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_I_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_I_Rec()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.RunModal(Report::"RFS Out", true, false, Rec);
        Assert.AreEqual('hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_C_RunModal_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.RunModal();
        Assert.AreEqual('hs[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_C_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_C_SetBefore_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hs[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_C_Rec_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.RunModal(Report::"RFS Out", true, false, Rec);
        Assert.AreEqual('hs[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_N_V_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_N_V_View_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[]H[2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageOut')]
    procedure Page_N_O_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); Pars := O.RunRequestPage();
        Assert.AreEqual('s[]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_P_V_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_P_V_View_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageOut')]
    procedure Page_P_O_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); Pars := O.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_I_V_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_I_V_View_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageOut')]
    procedure Page_I_O_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); Pars := O.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_C_V_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_C_V_View_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageOut')]
    procedure Page_C_O_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); Pars := O.RunRequestPage();
        Assert.AreEqual('s[Id: 2]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_G_V_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_G_V_View_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); Pars := V.RunRequestPage();
        Assert.AreEqual('s[]H[2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageOut')]
    procedure Page_G_O_RunRequestPage()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); Pars := O.RunRequestPage();
        Assert.AreEqual('s[]H[]', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_N_SaveAs_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_N_SaveAs_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_N_Execute_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.Execute(Report::"RFS Proc", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_P_SaveAs_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_P_SaveAs_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_P_Execute_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.Execute(Report::"RFS Proc", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_I_SaveAs_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_I_SaveAs_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.SaveAs(Report::"RFS Out", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Static_I_Execute_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.Execute(Report::"RFS Proc", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.Execute('');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_G_RunModal_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.RunModal();
        Assert.AreEqual('hs[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_G_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[]hr[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_G_SetBefore_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetIt(); O.RunModal();
        Assert.AreEqual('s[]hs[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_G_Rec_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        Report.RunModal(Report::"RFS Out", true, false, Rec);
        Assert.AreEqual('hs[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_G_V_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]H[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_N_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_P_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_I_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_C_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure SaveAs_G_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Out" id="95480"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('');
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_N_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('');
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_P_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('');
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_I_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('');
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_C_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('');
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Execute_G_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Proc" id="95481"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_N_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_N_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_N_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_N_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_P_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_P_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_P_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_P_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_I_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_I_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_I_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_I_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_C_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_C_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_C_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_C_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_G_View_NoPars()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_G_View_ParsPlain()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_G_View_ParsFilter()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 1..2;]12ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Kept_G_View_ParsOther()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        K.SetTableView(Rec); K.SetIt(); K.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RFS Kept" id="95482"><DataItems><DataItem name="Viewed">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, Target);
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_N_View_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[]hr[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_P_View_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hr[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_I_View_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('I', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hr[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_C_View_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hr[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_C_View_SetBefore_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[Id: 2]hs[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_G_View_SetBefore()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[]hr[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Taken')]
    procedure Taken_G_View_SetBefore_InHandler()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', true);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.SetIt(); O.RunModal();
        Assert.AreEqual('s[]hs[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Two_N_Run()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.UseRequestPage(false); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Two_N_View_Run()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.UseRequestPage(false); V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Two_C_Run()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.UseRequestPage(false); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[Id: 2]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Two_C_View_Run()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.UseRequestPage(false); V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[Id: 2]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Two_G_Run()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.UseRequestPage(false); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Two_G_View_Run()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.UseRequestPage(false); V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Save_N_View_Marked()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.Look(); O.SaveAs('', ReportFormat::Xml, Target); O.Look();
        Assert.AreEqual('l[]r[Id: 2..3;]23abl[Id: 2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Save_P_View_Marked()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        O.SetTableView(Rec); O.Look(); O.SaveAs('', ReportFormat::Xml, Target); O.Look();
        Assert.AreEqual('l[Id: 2]r[Id: 2..3;]23abl[Id: 2..3]', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_N_V_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]H[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_N_V_View_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('N', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]H[2..3]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_P_V_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.RunModal();
        Assert.AreEqual('s[Id: 2]H[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_P_V_View_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('P', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[Id: 2]H[2..3]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_C_V_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetIt(); V.RunModal();
        Assert.AreEqual('s[Id: 2]H[]r[;]123ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_C_V_View_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('C', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[Id: 2]H[2..3]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('Page')]
    procedure Page_G_V_View_RunModal()
    var
        Rec: Record "RFS Row";
        Blob: Codeunit "Temp Blob";
        Ref: RecordRef;
        V: Report "RFS Proc";
        O: Report "RFS Out";
        K: Report "RFS Kept";
        Target: OutStream;
        Pars: Text;
    begin
        Start('G', false);
        Rec.SetRange(Id, 2, 3);
        Blob.CreateOutStream(Target);
        V.SetTableView(Rec); V.SetIt(); V.RunModal();
        Assert.AreEqual('s[]H[2..3]r[Id: 2..3;]23ab', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure Taken(var R: Report "RFS Out")
    var
        Blob: Codeunit "Temp Blob";
        Target: OutStream;
    begin
        Log.Add('h');
        if Log.Inside() then
            R.SetIt();
        Blob.CreateOutStream(Target);
        R.SaveAs('', ReportFormat::Xml, Target);
    end;

    [RequestPageHandler]
    procedure Page(var P: TestRequestPage "RFS Proc")
    begin
        Log.Add('H[' + P.Row.GetFilter(Id) + ']');
        if Log.Mode() = 'H' then
            P.Row.SetFilter(Id, '1');
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageOut(var P: TestRequestPage "RFS Out")
    begin
        Log.Add('H[' + P.Row.GetFilter(Id) + ']');
        if Log.Mode() = 'H' then
            P.Row.SetFilter(Id, '1');
        P.OK().Invoke();
    end;

    local procedure Start(Mode: Text; Inside: Boolean)
    var
        Row: Record "RFS Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Commit();
        Log.Start(Mode, Inside);
    end;
}
