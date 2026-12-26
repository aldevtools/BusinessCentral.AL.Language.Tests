// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: which use of a report runs what in and around a [ReportHandler] is what is under test
// Fixtures used: shared Assert (60021); own tables, reports and codeunits "RHF ..."
// Probe (al-runner issues 6924 and 8084): the static run got a MarkedOnly record and a [ReportHandler] takes it over (all
//   tests but Direct_ and the two FirstUse_..._Plain_ tests, which run with no record).
//   - First and direct use: which use of a report variable runs OnInitReport and the OnInit of the request page, in a
//     procedure the handler calls (FirstUse_), and in a procedure the test calls with no handler (Direct_).
//   - Early read (EarlyRead_): a SaveAs in the handler itself (_Here_) or in a procedure it calls (_Helper_), over reports
//     whose OnInitReport or OnInit reads the data item, and over one where neither does (None).
//   - Own statement (Own_): a SaveAs statement of the handler itself (capital letter) reads the MarkedOnly record, one in a
//     procedure it calls (small letter) does not.
// These are a selection of the measured cells: every distinct answer of BC, every pair of report statement and place of the
// statement, and every run that ends in an error of BC.
// Every log is what BC 28.5 wrote. An error a test expects stands inside its log ("bad ...").
// BC versions: 27, 28, 29

codeunit 95341 "RHF Log"
{
    SingleInstance = true;

    var
        Text: TextBuilder;
        Calls: Integer;
        Plan: Text;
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

    procedure SetInitDoes(NewInitDoes: Text)
    begin
        InitDoes := NewInitDoes;
    end;

    procedure GetInitDoes(): Text
    begin
        exit(InitDoes);
    end;

    procedure SetPlan(NewPlan: Text)
    begin
        Plan := NewPlan;
    end;

    procedure GetPlan(): Text
    begin
        exit(Plan);
    end;
}

table 95310 "RHF Row"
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
        key(ByQty; Qty) { }
    }
}

table 95312 "RHF Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 95310 "RHF Page"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95315 "RHF Frame"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95320 "RHF None"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95321 "RHF Init"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
            Log.Add('rp.init');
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95322 "RHF Kind Page"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95323 "RHF Both"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95324 "RHF InitId"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init ' + Format(Row.Id));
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95325 "RHF PageId"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
            Log.Add('rp.init ' + Format(Row.Id));
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
}

report 95326 "RHF InitOther"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHF Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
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
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init ' + Format(Loc.Count()));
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
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHF Log";
        Loc: Record "RHF Row";
}

codeunit 95343 "RHF Saver"
{
    var
        Log: Codeunit "RHF Log";

    procedure DoThere(var Rep: Report "RHF Frame"; Step: Text[1])
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        case Step of
                's':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'p':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHF Frame" id="95315"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'c':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'v':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'f':
                    begin
                        Rep.UseRequestPage(false);
                        Log.Add('off');
                    end;
                'o':
                    begin
                        Log.Add('id ' + Rep.ObjectId(false));
                    end;
                'n':
                    Log.Add('nothing');
        end;
    end;
}

codeunit 95340 "RHF Handler Use Tests"
{
    Subtype = Test;

    var
        Rep3: Report "RHF Frame";
        Assert: Codeunit Assert;
        Log: Codeunit "RHF Log";

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CVVS()
    begin
        RunSteps('CVVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];view;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CBS()
    begin
        RunSteps('CBS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CBVS()
    begin
        RunSteps('CBVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CVBS()
    begin
        RunSteps('CVBS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];view;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_BS()
    begin
        RunSteps('BS', 'Log', true, true, 'init [];rp.init [];H;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_VBS()
    begin
        RunSteps('VBS', 'Log', true, true, 'init [];rp.init [];H;view;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_SCVS()
    begin
        RunSteps('SCVS', 'Log', true, true, 'init [];rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;clear;init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CCVS()
    begin
        RunSteps('CCVS', 'Log', true, true, 'init [];rp.init [];H;clear;clear;init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CTS()
    begin
        RunSteps('CTS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];on;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CTFVS()
    begin
        RunSteps('CTFVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];on;off;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CGS()
    begin
        RunSteps('CGS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];flag true;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CGVS()
    begin
        RunSteps('CGVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];flag true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CFGVS()
    begin
        RunSteps('CFGVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;flag false;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_FS()
    begin
        RunSteps('FS', 'Log', true, true, 'init [];rp.init [];H;off;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_FVS()
    begin
        RunSteps('FVS', 'Log', true, true, 'init [];rp.init [];H;off;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_SCFVS()
    begin
        RunSteps('SCFVS', 'Log', true, true, 'init [];rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;clear;init [];rp.init [];off;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CPS()
    begin
        RunSteps('CPS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];proc [] Id true;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CPVS()
    begin
        RunSteps('CPVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];proc [] Id true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CPFVS()
    begin
        RunSteps('CPFVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];proc [] Id true;off;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CFPS()
    begin
        RunSteps('CFPS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;proc [] Id true;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CFPVS()
    begin
        RunSteps('CFPVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;proc [] Id true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CVPS()
    begin
        RunSteps('CVPS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];view;proc [] Id true;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CFBS()
    begin
        RunSteps('CFBS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_COS()
    begin
        RunSteps('COS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];id Report 95310;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_COVS()
    begin
        RunSteps('COVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];id Report 95310;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CFCVS()
    begin
        RunSteps('CFCVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;clear;init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CVCFVS()
    begin
        RunSteps('CVCFVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];view;clear;init [];rp.init [];off;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CRVS()
    begin
        RunSteps('CRVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];H2;ran;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Log_CFRVS()
    begin
        RunSteps('CFRVS', 'Log', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;H2;ran;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Id_VS()
    begin
        RunSteps('VS', 'Id', true, true, 'init [];rp.init [];H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Id_CS()
    begin
        RunSteps('CS', 'Id', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Id_CPVS()
    begin
        RunSteps('CPVS', 'Id', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];proc [Id: 2] Id true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Id_CBS()
    begin
        RunSteps('CBS', 'Id', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Qty_CPVS()
    begin
        RunSteps('CPVS', 'Qty', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];proc [Qty: 20..30] Id true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Marked_Qty_CBS()
    begin
        RunSteps('CBS', 'Qty', true, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Log_CBS()
    begin
        RunSteps('CBS', 'Log', false, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Log_CBVS()
    begin
        RunSteps('CBVS', 'Log', false, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Log_CVBS()
    begin
        RunSteps('CVBS', 'Log', false, true, 'init [];rp.init [];H;clear;init [];rp.init [];view;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Log_BS()
    begin
        RunSteps('BS', 'Log', false, true, 'init [];rp.init [];H;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Log_VBS()
    begin
        RunSteps('VBS', 'Log', false, true, 'init [];rp.init [];H;view;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Log_CFBS()
    begin
        RunSteps('CFBS', 'Log', false, true, 'init [];rp.init [];H;clear;init [];rp.init [];off;bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Id_CBS()
    begin
        RunSteps('CBS', 'Id', false, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Marked_Qty_CBS()
    begin
        RunSteps('CBS', 'Qty', false, true, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_Window_Plain_Log_CBS()
    begin
        RunSteps('CBS', 'Log', true, false, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure FirstUse_NoWindow_Plain_Log_CBS()
    begin
        RunSteps('CBS', 'Log', false, false, 'init [];rp.init [];H;clear;init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    procedure Direct_Direct_Log_VS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('VS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_BS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('BS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];bad The RHF Page report does not have a DataItem that uses the table (Table 95312 RHF Other) specified in the function SetTableView.;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_TVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('TVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];on;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_FS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('FS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];off;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_PVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('PVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];proc [] Id true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_GVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('GVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];flag true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_OVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('OVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];id Report 95310;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_CVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('CVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('clear;init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_CFVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('CFVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('clear;init [];rp.init [];off;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Log_VSCVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('VSCVS');
        Log.SetInitDoes('Log');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;clear;init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    procedure Direct_Direct_Id_PVS()
    var
        Rep: Report "RHF Page";
    begin
        Start();
        Log.SetPlan('PVS');
        Log.SetInitDoes('Id');
        Steps(Rep);
        Assert.AreEqual('init [];rp.init [];proc [Id: 2] Id true;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHere')]
    procedure EarlyRead_None_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHere')]
    procedure EarlyRead_None_Here_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHere')]
    procedure EarlyRead_None_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHere')]
    procedure EarlyRead_None_Here_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHelper')]
    procedure EarlyRead_None_Helper_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHelper')]
    procedure EarlyRead_None_Helper_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHelper')]
    procedure EarlyRead_None_Helper_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;clear;init;rp.init;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NoneHelper')]
    procedure EarlyRead_None_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF None", true, false, Row);
        Assert.AreEqual('init;rp.init;H;clear;init;rp.init;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHere')]
    procedure EarlyRead_Init_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", true, false, Row);
        Assert.AreEqual('init [];rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHere')]
    procedure EarlyRead_Init_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", true, false, Row);
        Assert.AreEqual('init [];rp.init;H;clear;init [];rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHere')]
    procedure EarlyRead_Init_Here_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", true, false, Row);
        Assert.AreEqual('init [];rp.init;H;clear;init [];rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHere')]
    procedure EarlyRead_Init_Here_NoWindow_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", false, false, Row);
        Assert.AreEqual('init [];rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHelper')]
    procedure EarlyRead_Init_Helper_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", true, false, Row);
        Assert.AreEqual('init [];rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHelper')]
    procedure EarlyRead_Init_Helper_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", true, false, Row);
        Assert.AreEqual('init [];rp.init;H;clear;init [];rp.init;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHelper')]
    procedure EarlyRead_Init_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", true, false, Row);
        Assert.AreEqual('init [];rp.init;H;clear;init [];rp.init;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitHelper')]
    procedure EarlyRead_Init_Helper_NoWindow_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Init", false, false, Row);
        Assert.AreEqual('init [];rp.init;H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHere')]
    procedure EarlyRead_Page_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Kind Page", true, false, Row);
        Assert.AreEqual('init;rp.init [];H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHere')]
    procedure EarlyRead_Page_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Kind Page", true, false, Row);
        Assert.AreEqual('init;rp.init [];H;clear;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHelper')]
    procedure EarlyRead_Page_Helper_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Kind Page", true, false, Row);
        Assert.AreEqual('init;rp.init [];H;clear;init;rp.init [];pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageHelper')]
    procedure EarlyRead_Page_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Kind Page", true, false, Row);
        Assert.AreEqual('init;rp.init [];H;clear;init;rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BothHere')]
    procedure EarlyRead_Both_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Both", true, false, Row);
        Assert.AreEqual('init [];rp.init [];H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BothHere')]
    procedure EarlyRead_Both_Here_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Both", true, false, Row);
        Assert.AreEqual('init [];rp.init [];H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BothHere')]
    procedure EarlyRead_Both_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Both", true, false, Row);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BothHere')]
    procedure EarlyRead_Both_Here_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Both", true, false, Row);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BothHelper')]
    procedure EarlyRead_Both_Helper_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Both", true, false, Row);
        Assert.AreEqual('init [];rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BothHelper')]
    procedure EarlyRead_Both_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Both", true, false, Row);
        Assert.AreEqual('init [];rp.init [];H;clear;init [];rp.init [];view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHere')]
    procedure EarlyRead_InitId_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHere')]
    procedure EarlyRead_InitId_Here_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHere')]
    procedure EarlyRead_InitId_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;clear;init 0;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHere')]
    procedure EarlyRead_InitId_Here_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;clear;init 0;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHelper')]
    procedure EarlyRead_InitId_Helper_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHelper')]
    procedure EarlyRead_InitId_Helper_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHelper')]
    procedure EarlyRead_InitId_Helper_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;clear;init 0;rp.init;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitIdHelper')]
    procedure EarlyRead_InitId_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitId", true, false, Row);
        Assert.AreEqual('init 0;rp.init;H;clear;init 0;rp.init;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHere')]
    procedure EarlyRead_PageId_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHere')]
    procedure EarlyRead_PageId_Here_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHere')]
    procedure EarlyRead_PageId_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;clear;init;rp.init 0;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHere')]
    procedure EarlyRead_PageId_Here_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;clear;init;rp.init 0;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHelper')]
    procedure EarlyRead_PageId_Helper_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHelper')]
    procedure EarlyRead_PageId_Helper_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHelper')]
    procedure EarlyRead_PageId_Helper_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;clear;init;rp.init 0;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('PageIdHelper')]
    procedure EarlyRead_PageId_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF PageId", true, false, Row);
        Assert.AreEqual('init;rp.init 0;H;clear;init;rp.init 0;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHere')]
    procedure EarlyRead_InitOther_Here_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHere')]
    procedure EarlyRead_InitOther_Here_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHere')]
    procedure EarlyRead_InitOther_Here_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;clear;init 3;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHere')]
    procedure EarlyRead_InitOther_Here_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;clear;init 3;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHelper')]
    procedure EarlyRead_InitOther_Helper_Window_S()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('S');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHelper')]
    procedure EarlyRead_InitOther_Helper_Window_VS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('VS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHelper')]
    procedure EarlyRead_InitOther_Helper_Window_CS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;clear;init 3;rp.init;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InitOtherHelper')]
    procedure EarlyRead_InitOther_Helper_Window_CVS()
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan('CVS');
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF InitOther", true, false, Row);
        Assert.AreEqual('init 3;rp.init;H;clear;init 3;rp.init;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_xpSh()
    begin
        RunFrameSteps('xS', true, 'init;rp.init [];H;called;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_qp()
    begin
        RunFrameSteps('q', true, 'init;rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_kp()
    begin
        RunFrameSteps('k', true, 'init;rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_tp()
    begin
        RunFrameSteps('t', true, 'init;rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_zp()
    begin
        RunFrameSteps('z', true, 'init;rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_npChSh()
    begin
        RunFrameSteps('nCS', true, 'init;rp.init [];H;nothing;clear;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_cpvpSh()
    begin
        RunFrameSteps('cvS', true, 'init;rp.init [];H;clear;init;rp.init [];view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_spChSh()
    begin
        RunFrameSteps('sCS', true, 'init;rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;clear;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_ShChsp()
    begin
        RunFrameSteps('SCs', true, 'init;rp.init [];H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init [];pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_ShcpSh()
    begin
        RunFrameSteps('ScS', true, 'init;rp.init [];H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_spChsp()
    begin
        RunFrameSteps('sCs', true, 'init;rp.init [];H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;clear;init;rp.init [];pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_fpSh()
    begin
        RunFrameSteps('fS', true, 'init;rp.init [];H;off;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_Fhsp()
    begin
        RunFrameSteps('Fs', true, 'init;rp.init [];H;off;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_opSh()
    begin
        RunFrameSteps('oS', true, 'init;rp.init [];H;id Report 95315;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_ChFhsp()
    begin
        RunFrameSteps('CFs', true, 'init;rp.init [];H;clear;init;rp.init [];off;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_Ph()
    begin
        RunFrameSteps('P', true, 'init;rp.init [];H;rp.open;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_pp()
    begin
        RunFrameSteps('p', true, 'init;rp.init [];H;rp.open;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_Chpp()
    begin
        RunFrameSteps('Cp', true, 'init;rp.init [];H;clear;init;rp.init [];rp.open;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_cpPh()
    begin
        RunFrameSteps('cP', true, 'init;rp.init [];H;clear;init;rp.init [];rp.open;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_3()
    begin
        RunFrameSteps('3', true, 'init;rp.init [];H;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved3;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_5()
    begin
        RunFrameSteps('5', true, 'init;rp.init [];H;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved5;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_Sh2()
    begin
        RunFrameSteps('S2', true, 'init;rp.init [];H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved2;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_2sp()
    begin
        RunFrameSteps('2s', true, 'init;rp.init [];H;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved2;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_4Sh()
    begin
        RunFrameSteps('4S', true, 'init;rp.init [];H;init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved4;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_Window_npVhSh()
    begin
        RunFrameSteps('nVS', true, 'init;rp.init [];H;nothing;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('FrameStepsHandler')]
    procedure Own_NoWindow_Vhsp()
    begin
        RunFrameSteps('Vs', false, 'init;rp.init [];H;view;pre [Id: 1];predata Row [Id: 1] Id true 1;row 1;post;saved;');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Own_Window_Bare()
    begin
        RunFrameSteps('', true, 'init;rp.init [];pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;');
    end;

    local procedure RunSteps(Plan: Text; InitDoes: Text; ReqWindow: Boolean; Marked: Boolean; Expected: Text)
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan(Plan);
        Log.SetInitDoes(InitDoes);
        if Marked then begin
            Row.Get(2);
            Row.Mark(true);
            Row.Get(3);
            Row.Mark(true);
            Row.MarkedOnly(true);
            Report.Run(Report::"RHF Page", ReqWindow, false, Row);
        end else
            Report.Run(Report::"RHF Page", ReqWindow);
        Assert.AreEqual(Expected, Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure StepsHandler(var Rep: Report "RHF Page")
    begin
        if Log.NextCall() > 1 then begin
            Log.Add('H2');
            exit;
        end;
        Log.Add('H');
        Steps(Rep);
    end;

    local procedure Steps(var Rep: Report "RHF Page")
    var
        Row: Record "RHF Row";
        Other: Record "RHF Other";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
                'B':
                    begin
                        asserterror Rep.SetTableView(Other);
                        Log.Add('bad ' + GetLastErrorText());
                    end;
                'F':
                    begin
                        Rep.UseRequestPage(false);
                        Log.Add('off');
                    end;
                'T':
                    begin
                        Rep.UseRequestPage(true);
                        Log.Add('on');
                    end;
                'G':
                    Log.Add('flag ' + Format(Rep.UseRequestPage(), 0, 9));
                'P':
                    Log.Add('proc ' + Rep.ViewNow());
                'O':
                    Log.Add('id ' + Rep.ObjectId(false));
                'R':
                    begin
                        Rep.RunModal();
                        Log.Add('ran');
                    end;
            end;
    end;

    local procedure Start()
    var
        Row: Record "RHF Row";
        I: Integer;
        Discard: Text;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Qty := 40 - 10 * I;
            Row.Insert();
        end;
        Commit();
        Discard := Log.Take();
    end;

    [ReportHandler]
    procedure NoneHere(var Rep: Report "RHF None")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure NoneHelper(var Rep: Report "RHF None")
    begin
        DoNone(Rep);
    end;

    local procedure DoNone(var Rep: Report "RHF None")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure InitHere(var Rep: Report "RHF Init")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure InitHelper(var Rep: Report "RHF Init")
    begin
        DoInit(Rep);
    end;

    local procedure DoInit(var Rep: Report "RHF Init")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure PageHere(var Rep: Report "RHF Kind Page")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure PageHelper(var Rep: Report "RHF Kind Page")
    begin
        DoPage(Rep);
    end;

    local procedure DoPage(var Rep: Report "RHF Kind Page")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure BothHere(var Rep: Report "RHF Both")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure BothHelper(var Rep: Report "RHF Both")
    begin
        DoBoth(Rep);
    end;

    local procedure DoBoth(var Rep: Report "RHF Both")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure InitIdHere(var Rep: Report "RHF InitId")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure InitIdHelper(var Rep: Report "RHF InitId")
    begin
        DoInitId(Rep);
    end;

    local procedure DoInitId(var Rep: Report "RHF InitId")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure PageIdHere(var Rep: Report "RHF PageId")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure PageIdHelper(var Rep: Report "RHF PageId")
    begin
        DoPageId(Rep);
    end;

    local procedure DoPageId(var Rep: Report "RHF PageId")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure InitOtherHere(var Rep: Report "RHF InitOther")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    [ReportHandler]
    procedure InitOtherHelper(var Rep: Report "RHF InitOther")
    begin
        DoInitOther(Rep);
    end;

    local procedure DoInitOther(var Rep: Report "RHF InitOther")
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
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
            end;
    end;

    local procedure RunFrameSteps(Plan: Text; ReqWindow: Boolean; Expected: Text)
    var
        Row: Record "RHF Row";
    begin
        Start();
        Log.SetPlan(Plan);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHF Frame", ReqWindow, false, Row);
        Assert.AreEqual(Expected, Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure BareHandler(var Rep: Report "RHF Frame")
    var
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
    begin
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
    end;

    [ReportHandler]
    procedure FrameStepsHandler(var Rep: Report "RHF Frame")
    var
        Rep2: Report "RHF Frame";
        Other: Codeunit "RHF Saver";
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
        Plan: Text;
        I: Integer;
    begin
        Log.Add('H');
        Plan := Log.GetPlan();
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
                'S':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'P':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHF Frame" id="95315"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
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
                'F':
                    begin
                        Rep.UseRequestPage(false);
                        Log.Add('off');
                    end;
                'O':
                    begin
                        Log.Add('id ' + Rep.ObjectId(false));
                    end;
                's', 'p', 'c', 'v', 'f', 'o', 'n':
                    Act(Rep, Format(Plan[I]));
                'x':
                    Nothing();
                'q':
                    DoVal(Rep, 's');
                'k':
                    Other.DoThere(Rep, 's');
                't':
                    if not TryAct(Rep, 's') then
                        Log.Add(GetLastErrorText());
                'z':
                    Deeper(Rep);
                '2':
                    begin
                        Rep2.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved2');
                    end;
                '3':
                    begin
                        Rep3.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved3');
                    end;
                '4':
                    begin
                        Report.SaveAs(Report::"RHF Frame", '', ReportFormat::Xml, OutStr);
                        Log.Add('saved4');
                    end;
                '5':
                    begin
                        Rep2.SetTableView(Row);
                        Rep2.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved5');
                    end;
            end;
    end;

    local procedure Nothing()
    begin
        Log.Add('called');
    end;

    local procedure Deeper(var Rep: Report "RHF Frame")
    begin
        Act(Rep, 's');
    end;

    local procedure Act(var Rep: Report "RHF Frame"; Step: Text[1])
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        case Step of
                's':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'p':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHF Frame" id="95315"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'c':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'v':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'f':
                    begin
                        Rep.UseRequestPage(false);
                        Log.Add('off');
                    end;
                'o':
                    begin
                        Log.Add('id ' + Rep.ObjectId(false));
                    end;
                'n':
                    Log.Add('nothing');
        end;
    end;

    local procedure DoVal(Rep: Report "RHF Frame"; Step: Text[1])
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        case Step of
                's':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'p':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHF Frame" id="95315"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'c':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'v':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'f':
                    begin
                        Rep.UseRequestPage(false);
                        Log.Add('off');
                    end;
                'o':
                    begin
                        Log.Add('id ' + Rep.ObjectId(false));
                    end;
                'n':
                    Log.Add('nothing');
        end;
    end;

    [TryFunction]
    local procedure TryAct(var Rep: Report "RHF Frame"; Step: Text[1])
    var
        Row: Record "RHF Row";
        Target: Record "RHF Other" temporary;
        OutStr: OutStream;
    begin
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        case Step of
                's':
                    begin
                        Rep.SaveAs('', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'p':
                    begin
                        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHF Frame" id="95315"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
                        Log.Add('saved');
                    end;
                'c':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                    end;
                'v':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
                'f':
                    begin
                        Rep.UseRequestPage(false);
                        Log.Add('off');
                    end;
                'o':
                    begin
                        Log.Add('id ' + Rep.ObjectId(false));
                    end;
                'n':
                    Log.Add('nothing');
        end;
    end;
}
