// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-pagetype-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); this file defines the tables, pages and codeunits (objects 57900, 57901..57911 and 57965..57979)
// local object: the page shape (source table, no source table, temporary source table, triggers) is what the tests vary
// Probe (runner pull request 10794, page shapes it left unmeasured): a page of PageType ReportPreview opened by TestPage OpenEdit,
//   OpenView and OpenNew, over eight shapes: a source table (no trigger; OnInit; OnOpenPage; OnInit, OnOpenPage, OnQueryClosePage and
//   OnClosePage), no source table (no trigger; OnInit and OnOpenPage), a temporary source table (no trigger; OnInit and OnOpenPage).
//   A trigger writes a letter to a SingleInstance log. Read: whether the open raised (text and code), the field value and the
//   triggers that ran when it did not, whether Close then raised, and the triggers that ran by the end of the test.
// BC versions: 27, 28, 29 (the open of a ReportPreview page differs: see the Expect lines)
table 57900 "PSP RP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

codeunit 57965 "PSP RP Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(Entry: Text)
    begin
        Text += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Text;
        Text := '';
    end;
}

page 57966 "PSP RP Plain"
{
    PageType = ReportPreview;
    SourceTable = "PSP RP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP RP Log";
}

page 57967 "PSP RP Init"
{
    PageType = ReportPreview;
    SourceTable = "PSP RP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP RP Log";

    trigger OnInit()
    begin
        Log.Add('I;');
    end;
}

page 57968 "PSP RP Open"
{
    PageType = ReportPreview;
    SourceTable = "PSP RP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP RP Log";

    trigger OnOpenPage()
    begin
        Log.Add('O;');
    end;
}

page 57969 "PSP RP InitOpenClose"
{
    PageType = ReportPreview;
    SourceTable = "PSP RP Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP RP Log";

    trigger OnInit()
    begin
        Log.Add('I;');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('O;');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57974 "PSP RP NoSrc"
{
    PageType = ReportPreview;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Msg) { ApplicationArea = All; }
            }
        }
    }

    var
        Msg: Text;
        Log: Codeunit "PSP RP Log";
}

page 57977 "PSP RP NoSrcInitOpen"
{
    PageType = ReportPreview;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Msg) { ApplicationArea = All; }
            }
        }
    }

    var
        Msg: Text;
        Log: Codeunit "PSP RP Log";

    trigger OnInit()
    begin
        Log.Add('I;');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('O;');
    end;
}

page 57978 "PSP RP Temp"
{
    PageType = ReportPreview;
    SourceTable = "PSP RP Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP RP Log";
}

page 57979 "PSP RP TempInitOpen"
{
    PageType = ReportPreview;
    SourceTable = "PSP RP Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(F; Rec.Num) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP RP Log";

    trigger OnInit()
    begin
        Log.Add('I;');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('O;');
    end;
}

codeunit 57911 "PSP RP Open Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PSP RP Log";

    [Test]
    procedure Plain_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Plain";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Plain_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Plain";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Plain_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Plain";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '0');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Init_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Init";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Init_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Init";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Init_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Init";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;');
        Observer.Expect('F', '0');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Open_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Open";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Open_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Open";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Open_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Open";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'O;');
        Observer.Expect('F', '0');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure InitOpenClose_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP InitOpenClose";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', 'Q;C;');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure InitOpenClose_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP InitOpenClose";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', 'Q;C;');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure InitOpenClose_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP InitOpenClose";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '0');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', 'Q;C;');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoSrc_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP NoSrc";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoSrc_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP NoSrc";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoSrc_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP NoSrc";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('end|text', 'Sorry, the current permissions prevented the action. (Page 57974 PSP RP NoSrc Insert: AL Language Coverage Tests)');
        Observer.Expect('end|code', 'DB:ClientInsertDenied');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoSrcInitOpen_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP NoSrcInitOpen";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoSrcInitOpen_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP NoSrcInitOpen";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure NoSrcInitOpen_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP NoSrcInitOpen";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('end|text', 'Sorry, the current permissions prevented the action. (Page 57977 PSP RP NoSrcInitOpen Insert: AL Language Coverage Tests)');
        Observer.Expect('end|code', 'DB:ClientInsertDenied');
        Observer.Expect('logEnd', 'I;O;');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Temp_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Temp";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Temp_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Temp";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Temp_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP Temp";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', '');
        Observer.Expect('F', '0');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', '');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure TempInitOpen_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP TempInitOpen";
    begin
        Log.Take();
        asserterror begin
            P.OpenEdit();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure TempInitOpen_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP TempInitOpen";
    begin
        Log.Take();
        asserterror begin
            P.OpenView();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure TempInitOpen_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP RP TempInitOpen";
    begin
        Log.Take();
        asserterror begin
            P.OpenNew();
            Observer.Observe('opened', 'yes');
            Observer.Observe('log', Log.Take());
            Observer.Observe('F', P.F.Value());
            P.Close();
            Observer.Observe('closed', 'yes');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('end');
        Observer.Observe('logEnd', Log.Take());
#if BC29PLUS
        Observer.Expect('opened', 'yes');
        Observer.Expect('log', 'I;O;');
        Observer.Expect('F', '0');
        Observer.Expect('closed', 'yes');
        Observer.Expect('end|text', 'PSP_NO_ERROR');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('logEnd', '');
#else
        Observer.Expect('end|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('end|code', 'Expression');
        Observer.Expect('logEnd', 'I;O;');
#endif
        Observer.Verify();
    end;
}
