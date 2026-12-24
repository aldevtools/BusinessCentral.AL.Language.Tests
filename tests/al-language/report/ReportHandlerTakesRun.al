// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: which report kinds and which ways of running them call a [ReportHandler] is what is under test
// Fixtures used: shared Assert (60021); own table 95002, reports 95001 to 95005, codeunits 95280 and 95281;
//   layouts ReportHandlerRun* in _fixtures/layouts
// Probe (al-runner issues 6924 and 8084): a report that is not processing-only, with a Word, an RDLC, an Excel or no
//   layout, or with no request page declared, run with Report.Run, RunModal on a variable and Report.Execute. The
//   handler is called and the run ends there (Execute is asked for Word, RDLC and no layout only): the request page is initialized, and no OnPreReport, data item or
//   OnPostReport trigger runs. The report with no request page
//   declared runs its OnInitReport and then the handler.
// BC versions: 27, 28, 29

table 95002 "RHR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 95281 "RHR Log"
{
    SingleInstance = true;

    var
        Text: TextBuilder;

    procedure Add(Entry: Text)
    begin
        Text.Append(Entry + ';');
    end;

    procedure Take() Result: Text
    begin
        Result := Text.ToText();
        Text.Clear();
    end;
}

report 95001 "RHR Word"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95002 "RHR Rdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunRdlc.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95003 "RHR Excel"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(Id; "Entry No.") { }
            column(Number; "Entry No.") { }
            column(Name; "Entry No.") { }
            column(LineNo; "Entry No.") { }
            column(Tot; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Excel;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunExcel.xlsx';
        }
    }

    labels
    {
        LabelA = 'Label A';
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95004 "RHR NoLayout"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95005 "RHR Undeclared"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
}

codeunit 95280 "RHR Report Handler Run Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RHR Log";

    local procedure Start()
    var
        Row: Record "RHR Row";
        Discard: Text;
    begin
        Row.DeleteAll();
        Row."Entry No." := 1;
        Row.Insert();
        // Report.Run and RunModal stop the transaction when the row is still uncommitted.
        Commit();
        Discard := Log.Take();
    end;

    [Test]
    [HandlerFunctions('HandleWord')]
    procedure RunWordCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Word");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleWord')]
    procedure RunModalVarWordCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Word";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleWord')]
    procedure ExecuteWordCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Execute(Report::"RHR Word", '');
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleRdlc')]
    procedure RunRdlcCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Rdlc");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleRdlc')]
    procedure RunModalVarRdlcCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Rdlc";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleRdlc')]
    procedure ExecuteRdlcCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Execute(Report::"RHR Rdlc", '');
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleExcel')]
    procedure RunExcelCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Excel");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleExcel')]
    procedure RunModalVarExcelCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Excel";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoLayout')]
    procedure RunNoLayoutCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR NoLayout");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoLayout')]
    procedure RunModalVarNoLayoutCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR NoLayout";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoLayout')]
    procedure ExecuteNoLayoutCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Execute(Report::"RHR NoLayout", '');
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleUndeclared')]
    procedure RunUndeclaredCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Undeclared");
        Assert.AreEqual('init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleUndeclared')]
    procedure RunModalVarUndeclaredCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Undeclared";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;H;', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure HandleWord(var Rep: Report "RHR Word")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleRdlc(var Rep: Report "RHR Rdlc")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleExcel(var Rep: Report "RHR Excel")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleNoLayout(var Rep: Report "RHR NoLayout")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleUndeclared(var Rep: Report "RHR Undeclared")
    begin
        Log.Add('H');
    end;
}
