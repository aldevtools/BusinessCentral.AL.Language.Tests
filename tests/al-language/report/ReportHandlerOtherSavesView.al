// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: what a [ReportHandler] reads and may do with the report it takes over is what is under test
// Fixtures used: shared Assert (60021); own tables, reports, publisher, subscriber and codeunits "RHX ..."
// Probe (al-runner issues 6924 and 8084), next to the record view tests of the same folder:
//   - What a SaveAs, Execute or Print in and around a [ReportHandler] reads when the static run got a MarkedOnly record:
//     another report (Other_), a nested handler (Nested_), an event subscriber (Event_), a called procedure, Execute, Print
//     and RunModal (ExecPrint_, HandedOn_, Repeat_, Params_), a filter the request page's OnInit sets (OnInit_).
//   - Database writes in a [ReportHandler], by the way the report was run (Write_).
// These are a selection of the measured cells: every distinct answer of BC, every pair of report statement and place of the
// statement, and every run that ends in an error of BC.
// Every log is what BC 28.5 wrote. The last entry of a log is the error that ended the run ("end" = none); in the Write_
// logs that entry is the error text and then its error code, for example "DB:BWTMissing".
// BC versions: 27, 28, 29

codeunit 95287 "RHX Log"
{
    SingleInstance = true;

    var
        Text: TextBuilder;
        Calls: Integer;
        Plan: Text;
        Inner: Text;
        InitDoes: Text;

    procedure Add(Entry: Text)
    begin
        Text.Append(Entry + ';');
    end;

    procedure Take() Result: Text
    begin
        Result := Text.ToText();
        Text.Clear();
        Calls := 0;
    end;

    procedure NextCall(): Integer
    begin
        Calls += 1;
        exit(Calls);
    end;

    procedure Set(NewPlan: Text; NewInner: Text; NewInitDoes: Text)
    begin
        Plan := NewPlan;
        Inner := NewInner;
        InitDoes := NewInitDoes;
    end;

    procedure GetPlan(): Text
    begin
        exit(Plan);
    end;

    procedure GetInner(): Text
    begin
        exit(Inner);
    end;

    procedure GetInitDoes(): Text
    begin
        exit(InitDoes);
    end;
}

table 95010 "RHX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 95011 "RHX Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95012 "RHX Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95013 "RHX Trigger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 95019 "RHX Page"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHX Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init [' + Row.GetFilters() + ']');
            case Log.GetInitDoes() of
                'Id':
                    Row.SetRange(Id, 2);
                'Qty':
                    Row.SetRange(Qty, 20, 30);
            end;
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init [' + Row.GetFilters() + ']');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    procedure ViewNow(): Text
    begin
        exit('[' + Row.GetFilters() + ']');
    end;

    var
        Log: Codeunit "RHX Log";
}

report 95020 "RHX Same"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHX Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('S:predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('S:row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('S:rp.init [' + Row.GetFilters() + ']');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('S:rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('S:init [' + Row.GetFilters() + ']');
    end;

    trigger OnPreReport()
    begin
        Log.Add('S:pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('S:post');
    end;

    procedure ViewNow(): Text
    begin
        exit('[' + Row.GetFilters() + ']');
    end;

    var
        Log: Codeunit "RHX Log";
}

report 95021 "RHX Diff"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Item; "RHX Item")
        {
            column(Id_Item; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('D:predata [' + Item.GetFilters() + '] ' + Format(Item.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('D:row ' + Format(Item.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('D:rp.init [' + Item.GetFilters() + ']');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('D:rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('D:init [' + Item.GetFilters() + ']');
    end;

    trigger OnPreReport()
    begin
        Log.Add('D:pre [' + Item.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('D:post');
    end;

    procedure ViewNow(): Text
    begin
        exit('[' + Item.GetFilters() + ']');
    end;

    var
        Log: Codeunit "RHX Log";
}

codeunit 95288 "RHX Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnAsk(var Rep: Report "RHX Page"; Step: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAskValue(Rep: Report "RHX Page")
    begin
    end;
}

codeunit 95289 "RHX Sub"
{
    var
        Log: Codeunit "RHX Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RHX Pub", 'OnAsk', '', false, false)]
    local procedure Ask(var Rep: Report "RHX Page"; Step: Text)
    var
        Target: Record "RHX Target" temporary;
        Mine: Report "RHX Page";
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        case Step of
            's':
                Rep.SaveAs('', ReportFormat::Xml, OutStr);
            'o':
                Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
            'v':
                Mine.SaveAs('', ReportFormat::Xml, OutStr);
        end;
        Log.Add('sub ' + Step);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RHX Pub", 'OnAskValue', '', false, false)]
    local procedure AskValue(Rep: Report "RHX Page")
    var
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('sub value');
    end;

    [EventSubscriber(ObjectType::Table, Database::"RHX Trigger", 'OnAfterInsertEvent', '', false, false)]
    local procedure Inserted(var Rec: Record "RHX Trigger"; RunTrigger: Boolean)
    var
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
        Log.Add('sub table');
    end;
}

report 95029 "RHX Proc"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RHX Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('P:predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('P:row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('P:rp.init [' + Row.GetFilters() + ']');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('P:rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('P:init [' + Row.GetFilters() + ']');
    end;

    trigger OnPreReport()
    begin
        Log.Add('P:pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('P:post');
    end;

    procedure ViewNow(): Text
    begin
        exit('[' + Row.GetFilters() + ']');
    end;

    var
        Log: Codeunit "RHX Log";
}

codeunit 95303 "RHX Rows"
{
    trigger OnRun()
    var
        Log: Codeunit "RHX Log";
        Discard: Text;
    begin
        Make();
        Discard := Log.Take();
    end;

    procedure Make()
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
    begin
        Row.DeleteAll();
        Item.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Item.Id := 11;
        Item.Insert();
    end;
}

codeunit 95304 "RHX Writer"
{
    trigger OnRun()
    var
        Item: Record "RHX Item";
    begin
        Item.Id := 52;
        Item.Insert();
    end;
}

codeunit 95305 "RHX Write Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnWrite()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"RHX Write Pub", 'OnWrite', '', false, false)]
    local procedure Written()
    var
        Item: Record "RHX Item";
    begin
        Item.Id := 53;
        Item.Insert();
    end;
}

codeunit 95291 "RHX Handler Step Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RHX Log";

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_Su()
    begin
        RunSteps('S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_g()
    begin
        RunSteps('g', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];D:pre [Id: 12];D:predata [Id: 12] 1;D:row 12;D:post;savedDv;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_bSu()
    begin
        RunSteps('bS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];S:pre [];S:predata [] 3;S:row 1;S:row 2;S:row 3;S:post;savedS4;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_eSu()
    begin
        RunSteps('eS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];D:pre [];D:predata [] 3;D:row 11;D:row 12;D:row 13;D:post;savedD4;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_fSu()
    begin
        RunSteps('fS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];S:pre [Id: 1];S:predata [Id: 1] 1;S:row 1;S:post;savedSv;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_gSu()
    begin
        RunSteps('gS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];D:pre [Id: 12];D:predata [Id: 12] 1;D:row 12;D:post;savedDv;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_Sua()
    begin
        RunSteps('Sa', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;S:init [];S:rp.init [];S:pre [];S:predata [] 3;S:row 1;S:row 2;S:row 3;S:post;savedS;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_Sud()
    begin
        RunSteps('Sd', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;D:init [];D:rp.init [];D:pre [];D:predata [] 3;D:row 11;D:row 12;D:row 13;D:post;savedD;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_xa()
    begin
        RunSteps('.a', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];S:pre [];S:predata [] 3;S:row 1;S:row 2;S:row 3;S:post;savedS;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_xd()
    begin
        RunSteps('.d', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];D:pre [];D:predata [] 3;D:row 11;D:row 12;D:row 13;D:post;savedD;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Other_Window_xf()
    begin
        RunSteps('.f', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];S:pre [Id: 1];S:predata [Id: 1] 1;S:row 1;S:post;savedSv;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_h_inS()
    begin
        RunSteps('h', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;S:pre [];S:predata [] 3;S:row 1;S:row 2;S:row 3;S:post;saved.in;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_hSu_in0()
    begin
        RunSteps('hS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_h_inO()
    begin
        RunSteps('h', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_h_inP()
    begin
        RunSteps('h', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_HuSu_in0()
    begin
        RunSteps('HS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_HuSu_inS()
    begin
        RunSteps('HS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;S:pre [];S:predata [] 3;S:row 1;S:row 2;S:row 3;S:post;saved.in;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_HuSu_inO()
    begin
        RunSteps('HS', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_Hu_inP()
    begin
        RunSteps('H', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_i_inS()
    begin
        RunSteps('i', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;D:pre [];D:predata [] 3;D:row 11;D:row 12;D:row 13;D:post;saved.in;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_iSu_in0()
    begin
        RunSteps('iS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_iSu_inO()
    begin
        RunSteps('iS', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_i_inP()
    begin
        RunSteps('i', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_JuSu_inS()
    begin
        RunSteps('JS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;D:pre [];D:predata [] 3;D:row 11;D:row 12;D:row 13;D:post;saved.in;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_Ju_inO()
    begin
        RunSteps('J', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_Window_Ju_inP()
    begin
        RunSteps('J', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_j_inS()
    begin
        RunSteps('j', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_jSu_in0()
    begin
        RunSteps('jS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_j_inP()
    begin
        RunSteps('j', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_k_inS()
    begin
        RunSteps('k', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_kSu_in0()
    begin
        RunSteps('kS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_kSu_inO()
    begin
        RunSteps('kS', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_k_inP()
    begin
        RunSteps('k', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_m_inS()
    begin
        RunSteps('m', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_mSu_in0()
    begin
        RunSteps('mS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_m_inO()
    begin
        RunSteps('m', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_Window_m_inP()
    begin
        RunSteps('m', 'P', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_n_inS()
    begin
        RunSteps('n', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;S:pre [];S:predata [] 3;S:row 1;S:row 2;S:row 3;S:post;saved.in;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_nSu_in0()
    begin
        RunSteps('nS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_Window_n_inO()
    begin
        RunSteps('n', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,DiffHandler')]
    procedure Nested_NoWindow_JuSu_in0()
    begin
        RunSteps('JS', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;D:init [];D:rp.init [];DiffHandler;back;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Nested_NoWindow_j_inO()
    begin
        RunSteps('j', 'O', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler,SameHandler')]
    procedure Nested_NoWindow_n_inP()
    begin
        RunSteps('n', 'P', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;S:init [];S:rp.init [];SameHandler;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in2;back;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_Gu()
    begin
        RunSteps('G', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;sub o;raised;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_Ku()
    begin
        RunSteps('K', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;sub value;raised;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_Tu()
    begin
        RunSteps('T', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_CuEu()
    begin
        RunSteps('CE', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;sub s;raised;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_CuTu()
    begin
        RunSteps('CT', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;A transaction must be started before changes can be made to the database.;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_EuSu()
    begin
        RunSteps('ES', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;sub s;raised;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_IuSu()
    begin
        RunSteps('IS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;sub v;raised;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_TuSu()
    begin
        RunSteps('TS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_VuEu()
    begin
        RunSteps('VE', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;sub s;raised;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_xEu()
    begin
        RunSteps('.E', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;sub s;raised;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_Window_xTu()
    begin
        RunSteps('.T', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Event_NoWindow_EuSu()
    begin
        RunSteps('ES', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;sub s;raised;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure ExecPrint_Window_xZu()
    begin
        RunSteps('.Z', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;exec4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure ExecPrint_Window_xUu()
    begin
        RunSteps('.U', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;ran;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure ExecPrint_Window_xNu()
    begin
        RunSteps('.N', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;print2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure ExecPrint_Window_CuxWu()
    begin
        RunSteps('C.W', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];H2;print;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure ExecPrint_Window_SuXu()
    begin
        RunSteps('SX', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure ExecPrint_NoWindow_VuxXu()
    begin
        RunSteps('V.X', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;view;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Xu_inO()
    begin
        RunSteps('X', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_XuSu_inS()
    begin
        RunSteps('XS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Yu_inO()
    begin
        RunSteps('Y', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;execP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_YuSu_inS()
    begin
        RunSteps('YS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;execP;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Zu_inO()
    begin
        RunSteps('Z', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;exec4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_ZuSu_inS()
    begin
        RunSteps('ZS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec4;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Wu_inO()
    begin
        RunSteps('W', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;print;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_WuSu_inS()
    begin
        RunSteps('WS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;print;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Qu_inO()
    begin
        RunSteps('Q', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;printP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_xQu_inS()
    begin
        RunSteps('.Q', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;printP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_QuSu_inS()
    begin
        RunSteps('QS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;printP;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Ru_inO()
    begin
        RunSteps('R', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;print4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_xRu_inS()
    begin
        RunSteps('.R', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;print4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Uu_inO()
    begin
        RunSteps('U', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;ran;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_UuSu_inS()
    begin
        RunSteps('US', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;ran;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Mu_inO()
    begin
        RunSteps('M', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;exec2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_xMu_inS()
    begin
        RunSteps('.M', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Nu_inS()
    begin
        RunSteps('N', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;print2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_Window_Nu_inO()
    begin
        RunSteps('N', 'O', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved.in4;print2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_NoWindow_XuSu_inS()
    begin
        RunSteps('XS', 'S', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_NoWindow_YuSu_inS()
    begin
        RunSteps('YS', 'S', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;execP;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_NoWindow_WuSu_inS()
    begin
        RunSteps('WS', 'S', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;print;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_NoWindow_QuSu_inS()
    begin
        RunSteps('QS', 'S', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;printP;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure HandedOn_NoWindow_UuSu_inS()
    begin
        RunSteps('US', 'S', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;ran;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_PuSu()
    begin
        RunSteps('PS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_PuxSu()
    begin
        RunSteps('P.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_CuPuSu()
    begin
        RunSteps('CPS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_CuPuxSu()
    begin
        RunSteps('CP.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_x2()
    begin
        RunSteps('.2', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_4()
    begin
        RunSteps('4', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_x4()
    begin
        RunSteps('.4', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_VuSu()
    begin
        RunSteps('VS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_VuxSu()
    begin
        RunSteps('V.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_Au()
    begin
        RunSteps('A', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure OnInit_Window_Marked_Id_xAu()
    begin
        RunSteps('.A', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_PuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Log.Add('proc ' + Rep.ViewNow());
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_CuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Clear(Rep);
            Log.Add('clear');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_SuCuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Clear(Rep);
            Log.Add('clear');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_4()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
            Log.Add('saved4');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_2()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Mine.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved2');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_VuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SetTableView(Row);
            Log.Add('view');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_Au()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
            Log.Add('savedP');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_Xu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.Execute('');
            Log.Add('exec');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_FuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Id_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Qty_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure OnInit_Direct_Log_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', '');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_XuXu()
    begin
        RunSteps('XX', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_XuXuSu()
    begin
        RunSteps('XXS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;H2;exec;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_CuXuSu()
    begin
        RunSteps('CXS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];H2;exec;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_MuMu()
    begin
        RunSteps('MM', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;exec2;H2;exec2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_Mu2Su()
    begin
        RunSteps('M2S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;exec2;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved2;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_SuXuSu()
    begin
        RunSteps('SXS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;H2;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_Xu2()
    begin
        RunSteps('X2', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_VuXuSu()
    begin
        RunSteps('VXS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;H2;exec;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_XuVuSu()
    begin
        RunSteps('XVS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_XuCuSu()
    begin
        RunSteps('XCS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_XuSuSu()
    begin
        RunSteps('XSS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;pre [];predata [] 3;row 1;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_XuSuXu()
    begin
        RunSteps('XSX', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;pre [];predata [] 3;row 1;row 2;row 3;post;saved;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_NoWindow_SuXuSu()
    begin
        RunSteps('SXS', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;H2;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_NoWindow_XuSuSu()
    begin
        RunSteps('XSS', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;pre [];predata [] 3;row 1;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_Plain_SuXu()
    begin
        RunSteps('SX', '', '', true, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Repeat_Window_Plain_xYu()
    begin
        RunSteps('.Y', '', '', true, false);
        Assert.AreEqual('init [];rp.init [];H;H2;execP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_Run_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.Run(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_VarRun_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            RepPage.UseRequestPage(true);
            RepPage.Run();
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_VarRunModal_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            RepPage.UseRequestPage(true);
            RepPage.RunModal();
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_Run_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.Run(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_VarRun_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            RepProc.UseRequestPage(true);
            RepProc.Run();
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_VarRunModal_Window_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            RepProc.UseRequestPage(true);
            RepProc.RunModal();
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_Run_NoWindow_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.Run(Report::"RHX Page", false);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_VarRun_NoWindow_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            RepPage.UseRequestPage(false);
            RepPage.Run();
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_VarRunModal_NoWindow_Insert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('T', '', '');
        asserterror
        begin
            RepPage.UseRequestPage(false);
            RepPage.RunModal();
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_Modify()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('D', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_LockTable()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('L', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_CodeunitRun()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('c', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;run Yes;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_Procedure()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('p', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_CommitInsert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('K', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_Window_Event()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('e', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_Modify()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('D', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_LockTable()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('L', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_CodeunitRun()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('c', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;run Yes;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_Procedure()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('p', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_CommitInsert()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('K', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    procedure Write_Proc_RunModal_Window_Event()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('e', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Write_Page_RunModal_NoWindow_LockTable()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(true);
        Log.Set('L', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", false);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;found Yes;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Write_Page_RunModal_Window_Insert_AutoRollback()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(false);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure Write_Page_RunModal_Window_Insert_None()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        if Codeunit.Run(Codeunit::"RHX Rows") then;
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure Write_Proc_RunModal_Window_Insert_AutoRollback()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        Rows(false);
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;written;end;Dialog;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ProcHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure Write_Proc_RunModal_Window_Insert_None()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        if Codeunit.Run(Codeunit::"RHX Rows") then;
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Proc", true);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('P:init [];P:rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure Write_Page_RunModal_NoWindow_Insert_None()
    var
        RepPage: Report "RHX Page";
        RepProc: Report "RHX Proc";
    begin
        if Codeunit.Run(Codeunit::"RHX Rows") then;
        Log.Set('T', '', '');
        asserterror
        begin
            Report.RunModal(Report::"RHX Page", false);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Log.Add(GetLastErrorCode());
        Assert.AreEqual('init [];rp.init [];H;A transaction must be started before changes can be made to the database.;DB:BWTMissing;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_q_inS()
    begin
        RunSteps('q', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;printF;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_r_inS()
    begin
        RunSteps('r', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;print4F;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_ySu_in0()
    begin
        RunSteps('yS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;execF;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_xy_inS()
    begin
        RunSteps('.y', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;execF;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_XuSu_inS()
    begin
        RunSteps('XS', 'S', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_Plain_zSu_in0()
    begin
        RunSteps('zS', '', '', true, false);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];H2;exec4F;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_Window_Plain_XuSu_inS()
    begin
        RunSteps('XS', 'S', '', true, false);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_NoWindow_XuSu_inS()
    begin
        RunSteps('XS', 'S', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Params_NoWindow_Plain_XuSu_inS()
    begin
        RunSteps('XS', 'S', '', false, false);
        Assert.AreEqual('init [];rp.init [];H;H2;pre [];predata [] 3;row 1;row 2;row 3;post;saved.in;exec;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure StepsHandler(var Rep: Report "RHX Page")
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Target: Record "RHX Target" temporary;
        Trig: Record "RHX Trigger";
        Mine: Report "RHX Page";
        SameRep: Report "RHX Same";
        DiffRep: Report "RHX Diff";
        Pub: Codeunit "RHX Pub";
        OutStr: OutStream;
        Plan: Text;
        Step: Text[1];
        I: Integer;
    begin
        if Log.NextCall() > 1 then begin
            Log.Add('H2');
            InnerSteps(Rep);
            exit;
        end;
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Item.SetRange(Id, 12);
        Target.Data.CreateOutStream(OutStr);
        I := 1;
        while I <= StrLen(Plan) do begin
            Step := CopyStr(Plan, I, 1);
            if Step = '.' then begin
                I += 1;
                Act(Rep, CopyStr(Plan, I, 1));
            end else
                case Step of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved');
                end;
            'a':
                begin
                    SameRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedS');
                end;
            'b':
                begin
                    Report.SaveAs(Report::"RHX Same", '', ReportFormat::Xml, OutStr);
                    Log.Add('savedS4');
                end;
            'd':
                begin
                    DiffRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedD');
                end;
            'e':
                begin
                    Report.SaveAs(Report::"RHX Diff", '', ReportFormat::Xml, OutStr);
                    Log.Add('savedD4');
                end;
            'f':
                begin
                    SameRep.SetTableView(Row);
                    SameRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedSv');
                end;
            'g':
                begin
                    DiffRep.SetTableView(Item);
                    DiffRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedDv');
                end;
            'h':
                begin
                    Report.Run(Report::"RHX Same", false);
                    Log.Add('back');
                end;
            'H':
                begin
                    Report.Run(Report::"RHX Same", true);
                    Log.Add('back');
                end;
            'i':
                begin
                    Report.Run(Report::"RHX Diff", false);
                    Log.Add('back');
                end;
            'J':
                begin
                    Report.Run(Report::"RHX Diff", true);
                    Log.Add('back');
                end;
            'j':
                begin
                    Report.Run(Report::"RHX Page", false);
                    Log.Add('back');
                end;
            'k':
                begin
                    Report.Run(Report::"RHX Page", true);
                    Log.Add('back');
                end;
            'm':
                begin
                    Mine.RunModal();
                    Log.Add('back');
                end;
            'n':
                begin
                    SameRep.RunModal();
                    Log.Add('back');
                end;
            'C':
                begin
                    Clear(Rep);
                    Log.Add('clear');
                end;
            'V':
                begin
                    Rep.SetTableView(Row);
                    Log.Add('view');
                end;
            'E':
                begin
                    Pub.OnAsk(Rep, 's');
                    Log.Add('raised');
                end;
            'G':
                begin
                    Pub.OnAsk(Rep, 'o');
                    Log.Add('raised');
                end;
            'I':
                begin
                    Pub.OnAsk(Rep, 'v');
                    Log.Add('raised');
                end;
            'K':
                begin
                    Pub.OnAskValue(Rep);
                    Log.Add('raised');
                end;
            'T':
                begin
                    Trig.Id := 1;
                    Trig.Insert(true);
                    Log.Add('inserted');
                end;
            'X':
                begin
                    Rep.Execute('');
                    Log.Add('exec');
                end;
            'Y':
                begin
                    Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
                    Log.Add('execP');
                end;
            'Z':
                begin
                    Report.Execute(Report::"RHX Page", '');
                    Log.Add('exec4');
                end;
            'W':
                begin
                    Rep.Print('');
                    Log.Add('print');
                end;
            'Q':
                begin
                    Rep.Print('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
                    Log.Add('printP');
                end;
            'R':
                begin
                    Report.Print(Report::"RHX Page", '');
                    Log.Add('print4');
                end;
            'U':
                begin
                    Rep.RunModal();
                    Log.Add('ran');
                end;
            'M':
                begin
                    Mine.Execute('');
                    Log.Add('exec2');
                end;
            'N':
                begin
                    Mine.Print('');
                    Log.Add('print2');
                end;
            'P':
                begin
                    Log.Add('proc ' + Rep.ViewNow());
                end;
            '2':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved2');
                end;
            '4':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved4');
                end;
            'A':
                begin
                    Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                    Log.Add('savedP');
                end;
            'y':
                begin
                    Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('execF');
                end;
            'q':
                begin
                    Rep.Print('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('printF');
                end;
            'z':
                begin
                    Report.Execute(Report::"RHX Page", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('exec4F');
                end;
            'r':
                begin
                    Report.Print(Report::"RHX Page", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('print4F');
                end;
        end;
            I += 1;
        end;
    end;

    local procedure Act(var Rep: Report "RHX Page"; Step: Text[1])
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Target: Record "RHX Target" temporary;
        Trig: Record "RHX Trigger";
        Mine: Report "RHX Page";
        SameRep: Report "RHX Same";
        DiffRep: Report "RHX Diff";
        Pub: Codeunit "RHX Pub";
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Item.SetRange(Id, 12);
        Target.Data.CreateOutStream(OutStr);
        case Step of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved');
                end;
            'a':
                begin
                    SameRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedS');
                end;
            'b':
                begin
                    Report.SaveAs(Report::"RHX Same", '', ReportFormat::Xml, OutStr);
                    Log.Add('savedS4');
                end;
            'd':
                begin
                    DiffRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedD');
                end;
            'e':
                begin
                    Report.SaveAs(Report::"RHX Diff", '', ReportFormat::Xml, OutStr);
                    Log.Add('savedD4');
                end;
            'f':
                begin
                    SameRep.SetTableView(Row);
                    SameRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedSv');
                end;
            'g':
                begin
                    DiffRep.SetTableView(Item);
                    DiffRep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('savedDv');
                end;
            'h':
                begin
                    Report.Run(Report::"RHX Same", false);
                    Log.Add('back');
                end;
            'H':
                begin
                    Report.Run(Report::"RHX Same", true);
                    Log.Add('back');
                end;
            'i':
                begin
                    Report.Run(Report::"RHX Diff", false);
                    Log.Add('back');
                end;
            'J':
                begin
                    Report.Run(Report::"RHX Diff", true);
                    Log.Add('back');
                end;
            'j':
                begin
                    Report.Run(Report::"RHX Page", false);
                    Log.Add('back');
                end;
            'k':
                begin
                    Report.Run(Report::"RHX Page", true);
                    Log.Add('back');
                end;
            'm':
                begin
                    Mine.RunModal();
                    Log.Add('back');
                end;
            'n':
                begin
                    SameRep.RunModal();
                    Log.Add('back');
                end;
            'C':
                begin
                    Clear(Rep);
                    Log.Add('clear');
                end;
            'V':
                begin
                    Rep.SetTableView(Row);
                    Log.Add('view');
                end;
            'E':
                begin
                    Pub.OnAsk(Rep, 's');
                    Log.Add('raised');
                end;
            'G':
                begin
                    Pub.OnAsk(Rep, 'o');
                    Log.Add('raised');
                end;
            'I':
                begin
                    Pub.OnAsk(Rep, 'v');
                    Log.Add('raised');
                end;
            'K':
                begin
                    Pub.OnAskValue(Rep);
                    Log.Add('raised');
                end;
            'T':
                begin
                    Trig.Id := 1;
                    Trig.Insert(true);
                    Log.Add('inserted');
                end;
            'X':
                begin
                    Rep.Execute('');
                    Log.Add('exec');
                end;
            'Y':
                begin
                    Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
                    Log.Add('execP');
                end;
            'Z':
                begin
                    Report.Execute(Report::"RHX Page", '');
                    Log.Add('exec4');
                end;
            'W':
                begin
                    Rep.Print('');
                    Log.Add('print');
                end;
            'Q':
                begin
                    Rep.Print('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
                    Log.Add('printP');
                end;
            'R':
                begin
                    Report.Print(Report::"RHX Page", '');
                    Log.Add('print4');
                end;
            'U':
                begin
                    Rep.RunModal();
                    Log.Add('ran');
                end;
            'M':
                begin
                    Mine.Execute('');
                    Log.Add('exec2');
                end;
            'N':
                begin
                    Mine.Print('');
                    Log.Add('print2');
                end;
            'P':
                begin
                    Log.Add('proc ' + Rep.ViewNow());
                end;
            '2':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved2');
                end;
            '4':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved4');
                end;
            'A':
                begin
                    Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                    Log.Add('savedP');
                end;
            'y':
                begin
                    Rep.Execute('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('execF');
                end;
            'q':
                begin
                    Rep.Print('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('printF');
                end;
            'z':
                begin
                    Report.Execute(Report::"RHX Page", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('exec4F');
                end;
            'r':
                begin
                    Report.Print(Report::"RHX Page", '<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>');
                    Log.Add('print4F');
                end;
        end;
    end;

    local procedure InnerSteps(var Rep: Report "RHX Page")
    var
        Target: Record "RHX Target" temporary;
        Mine: Report "RHX Page";
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        case Log.GetInner() of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in');
                end;
            'O':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in4');
                end;
            'P':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in2');
                end;
        end;
    end;

    local procedure Start()
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Trig: Record "RHX Trigger";
        I: Integer;
        Discard: Text;
    begin
        Row.DeleteAll();
        Item.DeleteAll();
        Trig.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Qty := 40 - 10 * I;
            Row.Insert();
            Item.Id := 10 + I;
            Item.Insert();
        end;
        Commit();
        Discard := Log.Take();
    end;

    local procedure RunSteps(Plan: Text; Inner: Text; InitDoes: Text; ReqWindow: Boolean; Marked: Boolean)
    var
        Row: Record "RHX Row";
    begin
        Start();
        Log.Set(Plan, Inner, InitDoes);
        asserterror
        begin
            if Marked then begin
                Row.Get(2);
                Row.Mark(true);
                Row.Get(3);
                Row.Mark(true);
                Row.MarkedOnly(true);
                Report.Run(Report::"RHX Page", ReqWindow, false, Row);
            end else
                Report.Run(Report::"RHX Page", ReqWindow);
            Error('end');
        end;
        Log.Add(GetLastErrorText());
    end;

    [ReportHandler]
    procedure SameHandler(var Rep: Report "RHX Same")
    var
        Target: Record "RHX Target" temporary;
        Mine: Report "RHX Page";
        OutStr: OutStream;
    begin
        Log.Add('SameHandler');
        Target.Data.CreateOutStream(OutStr);
        case Log.GetInner() of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in');
                end;
            'O':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in4');
                end;
            'P':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in2');
                end;
        end;
    end;

    [ReportHandler]
    procedure DiffHandler(var Rep: Report "RHX Diff")
    var
        Target: Record "RHX Target" temporary;
        Mine: Report "RHX Page";
        OutStr: OutStream;
    begin
        Log.Add('DiffHandler');
        Target.Data.CreateOutStream(OutStr);
        case Log.GetInner() of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in');
                end;
            'O':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in4');
                end;
            'P':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in2');
                end;
        end;
    end;

    [ReportHandler]
    procedure PageHandler(var Rep: Report "RHX Page")
    begin
        Log.Add('H');
        Steps();
    end;

    [ReportHandler]
    procedure ProcHandler(var Rep: Report "RHX Proc")
    begin
        Log.Add('H');
        Steps();
    end;

    local procedure Steps()
    var
        Item: Record "RHX Item";
        Pub: Codeunit "RHX Write Pub";
    begin
        Item.Id := 50;
        case Log.GetPlan() of
            'T':
                Item.Insert();
            'D':
                begin
                    Item.Get(11);
                    Item.Modify();
                end;
            'L':
                begin
                    Item.LockTable();
                    Log.Add('found ' + Format(Item.FindFirst()));
                end;
            'c':
                Log.Add('run ' + Format(Codeunit.Run(Codeunit::"RHX Writer")));
            'p':
                Write();
            'K':
                begin
                    Commit();
                    Item.Insert();
                end;
            'e':
                Pub.OnWrite();
        end;
        Log.Add('written');
    end;

    local procedure Write()
    var
        Item: Record "RHX Item";
    begin
        Item.Id := 51;
        Item.Insert();
    end;

    local procedure Rows(WithCommit: Boolean)
    var
        Make: Codeunit "RHX Rows";
        Discard: Text;
    begin
        Make.Make();
        if WithCommit then
            Commit();
        Discard := Log.Take();
    end;

    // A filter or a mark that the report's own code set on a data item before the [ReportHandler] took the run.

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_Su()
    begin
        RunSteps('S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_PuSu()
    begin
        RunSteps('PS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_PuxSu()
    begin
        RunSteps('P.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_CuPuSu()
    begin
        RunSteps('CPS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_CuPuxSu()
    begin
        RunSteps('CP.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_2()
    begin
        RunSteps('2', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_x2()
    begin
        RunSteps('.2', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_4()
    begin
        RunSteps('4', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_x4()
    begin
        RunSteps('.4', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_VuSu()
    begin
        RunSteps('VS', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_VuxSu()
    begin
        RunSteps('V.S', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_Au()
    begin
        RunSteps('A', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_xAu()
    begin
        RunSteps('.A', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_Xu()
    begin
        RunSteps('X', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Id_xXu()
    begin
        RunSteps('.X', '', 'Id', true, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_Su()
    begin
        RunSteps('S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_PuSu()
    begin
        RunSteps('PS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_PuxSu()
    begin
        RunSteps('P.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_CuPuSu()
    begin
        RunSteps('CPS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_CuPuxSu()
    begin
        RunSteps('CP.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_2()
    begin
        RunSteps('2', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_x2()
    begin
        RunSteps('.2', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_4()
    begin
        RunSteps('4', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_x4()
    begin
        RunSteps('.4', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_VuSu()
    begin
        RunSteps('VS', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_VuxSu()
    begin
        RunSteps('V.S', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_Au()
    begin
        RunSteps('A', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_xAu()
    begin
        RunSteps('.A', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_Xu()
    begin
        RunSteps('X', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Id_xXu()
    begin
        RunSteps('.X', '', 'Id', false, true);
        Assert.AreEqual('init [];rp.init [];H;H2;exec;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Qty_Su()
    begin
        RunSteps('S', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Qty_xSu()
    begin
        RunSteps('.S', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Qty_CuSu()
    begin
        RunSteps('CS', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Qty_CuxSu()
    begin
        RunSteps('C.S', '', 'Qty', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Log_Su()
    begin
        RunSteps('S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Log_xSu()
    begin
        RunSteps('.S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Log_CuSu()
    begin
        RunSteps('CS', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Marked_Log_CuxSu()
    begin
        RunSteps('C.S', '', '', true, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Qty_Su()
    begin
        RunSteps('S', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Qty_xSu()
    begin
        RunSteps('.S', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Qty_CuSu()
    begin
        RunSteps('CS', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Qty_CuxSu()
    begin
        RunSteps('C.S', '', 'Qty', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Log_Su()
    begin
        RunSteps('S', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Log_xSu()
    begin
        RunSteps('.S', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Log_CuSu()
    begin
        RunSteps('CS', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata [Marked: Yes] 2;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Marked_Log_CuxSu()
    begin
        RunSteps('C.S', '', '', false, true);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Plain_Id_Su()
    begin
        RunSteps('S', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Plain_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Plain_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure Window_Plain_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', true, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Plain_Id_Su()
    begin
        RunSteps('S', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Plain_Id_xSu()
    begin
        RunSteps('.S', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Plain_Id_CuSu()
    begin
        RunSteps('CS', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('OnInitStepsHandler')]
    procedure NoWindow_Plain_Id_CuxSu()
    begin
        RunSteps('C.S', '', 'Id', false, false);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_Su()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_PuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Log.Add('proc ' + Rep.ViewNow());
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];proc [Id: 2];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_CuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Clear(Rep);
            Log.Add('clear');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_SuCuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Clear(Rep);
            Log.Add('clear');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;clear;init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_4()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
            Log.Add('saved4');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_2()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Mine.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved2');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved2;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_VuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SetTableView(Row);
            Log.Add('view');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];view;pre [Id: 1];predata [Id: 1] 1;row 1;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_Au()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
            Log.Add('savedP');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];rp.open;pre [];predata [] 3;row 1;row 2;row 3;post;savedP;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_Xu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.Execute('');
            Log.Add('exec');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_FuSu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Id_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Id');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Qty_Su()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Qty_4()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
            Log.Add('saved4');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved4;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Qty_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', 'Qty');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Log_Su()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', '');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.SaveAs('', ReportFormat::Xml, OutStr);
            Log.Add('saved');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];pre [];predata [] 3;row 1;row 2;row 3;post;saved;end;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Log_FuUu()
    var
        Rep: Report "RHX Page";
        Mine: Report "RHX Page";
        Row: Record "RHX Row";
        Target: Record "RHX Target" temporary;
        OutStr: OutStream;
    begin
        Start();
        Log.Set('', '', '');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        asserterror
        begin
            Rep.UseRequestPage(false);
            Log.Add('off');
            Rep.RunModal();
            Log.Add('ran');
            Error('end');
        end;
        Log.Add(GetLastErrorText());
        Assert.AreEqual('init [];rp.init [];off;Report 95019 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.;', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure OnInitStepsHandler(var Rep: Report "RHX Page")
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Target: Record "RHX Target" temporary;
        Trig: Record "RHX Trigger";
        Mine: Report "RHX Page";
        SameRep: Report "RHX Same";
        DiffRep: Report "RHX Diff";
        Pub: Codeunit "RHX Pub";
        OutStr: OutStream;
        Plan: Text;
        Step: Text[1];
        I: Integer;
    begin
        if Log.NextCall() > 1 then begin
            Log.Add('H2');
            InnerOnInitSteps(Rep);
            exit;
        end;
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Item.SetRange(Id, 12);
        Target.Data.CreateOutStream(OutStr);
        I := 1;
        while I <= StrLen(Plan) do begin
            Step := CopyStr(Plan, I, 1);
            if Step = '.' then begin
                I += 1;
                ActOnInit(Rep, CopyStr(Plan, I, 1));
            end else
                case Step of
                'S':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'C':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'V':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'P':
                    begin
                        Log.Add('proc ' + Rep.ViewNow());
                    end;
                '2':
                    begin
                        Mine.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved2');
                    end;
                '4':
                    begin
                        Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                        Log.Add('saved4');
                    end;
                'A':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('savedP');
                    end;
                'X':
                    begin
                        Rep.Execute('');
                        Log.Add('exec');
                    end;
        end;
            I += 1;
        end;
    end;

    local procedure ActOnInit(var Rep: Report "RHX Page"; Step: Text[1])
    var
        Row: Record "RHX Row";
        Item: Record "RHX Item";
        Target: Record "RHX Target" temporary;
        Trig: Record "RHX Trigger";
        Mine: Report "RHX Page";
        SameRep: Report "RHX Same";
        DiffRep: Report "RHX Diff";
        Pub: Codeunit "RHX Pub";
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Item.SetRange(Id, 12);
        Target.Data.CreateOutStream(OutStr);
        case Step of
                'S':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'C':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'V':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'P':
                    begin
                        Log.Add('proc ' + Rep.ViewNow());
                    end;
                '2':
                    begin
                        Mine.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved2');
                    end;
                '4':
                    begin
                        Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                        Log.Add('saved4');
                    end;
                'A':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHX Page" id="95019"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('savedP');
                    end;
                'X':
                    begin
                        Rep.Execute('');
                        Log.Add('exec');
                    end;
        end;
    end;

    local procedure InnerOnInitSteps(var Rep: Report "RHX Page")
    var
        Target: Record "RHX Target" temporary;
        Mine: Report "RHX Page";
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        case Log.GetInner() of
            'S':
                begin
                    Rep.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in');
                end;
            'O':
                begin
                    Report.SaveAs(Report::"RHX Page", '', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in4');
                end;
            'P':
                begin
                    Mine.SaveAs('', ReportFormat::Xml, OutStr);
                    Log.Add('saved.in2');
                end;
        end;
    end;
}
