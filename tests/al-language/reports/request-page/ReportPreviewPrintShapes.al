// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-preview-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope (Cloud-compatible)
// Fixtures used: W3 Row (67698)
// local object: the triggers, data items and columns of a report are what is measured; the runs commit
// The reports of codeunit 89913 "RPT ReqShape Tests". A trigger notes itself with CurrReport.Preview in codeunit 89911 "RPT ReqShape Log",
// which also does with the CloseAction what the test asks for.

codeunit 89911 "RPT ReqShape Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Shape: Text;

    procedure Reset(NewShape: Text)
    begin
        Entries := '';
        Shape := NewShape;
    end;

    procedure Add(What: Text)
    begin
        Entries += What + ';';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
    end;

    procedure Query(CloseAction: Action): Boolean
    var
        Kept: Action;
        Listed: Action;
        Slots: array[2] of Action;
        Taken: List of [Action];
        Held: Variant;
        Counts: Dictionary of [Action, Integer];
        Number: Integer;
        Fraction: Decimal;
        Own: Option A,B,C;
        Row: Record "W3 Row";
        Ref: RecordRef;
        Cell: FieldRef;
    begin
        case Shape of
            'parameter':
                begin
                    ByVar(Kept, CloseAction);
                    Add('by var ' + Format(Kept) + ' ' + Format(Kept = CloseAction));
                end;
            'result':
                Add('result ' + Format(Same(CloseAction)));
            'array':
                begin
                    Slots[2] := CloseAction;
                    Add('array ' + Format(Slots[1]) + ' ' + Format(Slots[2]));
                end;
            'list':
                begin
                    Taken.Add(CloseAction);
                    Taken.Get(1, Listed);
                    Add('list ' + Format(Listed) + ' ' + Format(Taken.Contains(CloseAction)) + ' ' + Format(Taken.Contains(Action::OK)));
                end;
            'variant':
                begin
                    Held := CloseAction;
                    Kept := Held;
                    Add('variant ' + Format(Held.IsAction()) + ' ' + Format(Held.IsOption()) + ' ' + Format(Kept));
                end;
            'cleared':
                begin
                    Kept := CloseAction;
                    Clear(Kept);
                    Add('cleared ' + Format(Kept));
                    Kept := CloseAction;
                    Kept := Action::No;
                    Add('overwritten ' + Format(Kept));
                end;
            'variant to integer':
                begin
                    Held := CloseAction;
                    Number := Held;
                    Add('integer ' + Format(Number));
                end;
            'variant to decimal':
                begin
                    Held := CloseAction;
                    Fraction := Held;
                    Add('decimal ' + Format(Fraction));
                end;
            'variant to option':
                begin
                    Held := CloseAction;
                    Own := Held;
                    Add('option ' + Format(Own));
                end;
            'integer field':
                begin
                    Ref.Open(Database::"W3 Row");
                    Cell := Ref.Field(1);
                    Cell.Value := CloseAction;
                    Add('field ' + Format(Cell.Value));
                end;
            'decimal field':
                begin
                    Ref.Open(Database::"W3 Row");
                    Cell := Ref.Field(3);
                    Cell.Value := CloseAction;
                    Add('field ' + Format(Cell.Value));
                end;
            'field filter':
                begin
                    Ref.Open(Database::"W3 Row");
                    Cell := Ref.Field(1);
                    Cell.SetRange(CloseAction);
                    Add('filter ' + Cell.GetFilter());
                end;
            'get':
                begin
                    Add('get ' + Format(Row.Get(CloseAction)));
                end;
            'index of':
                begin
                    Taken.Add(Action::OK);
                    Taken.Add(CloseAction);
                    Add('index ' + Format(Taken.IndexOf(CloseAction)));
                end;
            'dictionary key':
                begin
                    Counts.Add(CloseAction, 5);
                    Add('key ' + Format(Counts.Get(CloseAction)) + ' ' + Format(Counts.ContainsKey(Action::OK)));
                end;
            'ternary':
                begin
                    Kept := CloseAction <> Action::OK ? CloseAction : Action::OK;
                    Add('ternary ' + Format(Kept));
                end;
            else
                Add('query ' + Format(CloseAction));
        end;
        exit(true);
    end;

    local procedure ByVar(var Target: Action; Source: Action)
    begin
        Target := Source;
    end;

    local procedure Same(Source: Action): Action
    begin
        exit(Source);
    end;
}

report 89887 "RPT ReqShape Main"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeMain.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89888 "RPT ReqShape Skip"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
                if Row.Id = 1 then
                    CurrReport.Skip();
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeSkip.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89889 "RPT ReqShape Break"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
                if Row.Id = 2 then
                    CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeBreak.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89890 "RPT ReqShape Quit"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
                if Row.Id = 2 then
                    CurrReport.Quit();
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeQuit.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89891 "RPT ReqShape Nested Fields"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Id) { }
        dataitem(Child; "W3 Row")
        {
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Child ' + Format(Child.Id));
            end;
        }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeNestedFields.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89892 "RPT ReqShape Outer"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeOuter.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
        Inner.UseRequestPage(false);
        Inner.Run();
        Note('pre goes on');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;

    var
        Inner: Report "RPT ReqShape Item Column";
}

report 89893 "RPT ReqShape Item Column"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Id) { }
            column(D; Format(Id)) { }
            column(E; Amount + 1) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeItemColumn.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89894 "RPT ReqShape No Row"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeNoRow.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89895 "RPT ReqShape All Skipped"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
                CurrReport.Skip();
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeAllSkipped.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89896 "RPT ReqShape First Break"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeFirstBreak.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89897 "RPT ReqShape No Column"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeNoColumn.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89898 "RPT ReqShape Processing"
{
    UsageCategory = None;
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89899 "RPT ReqShape Second Only"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
        dataitem(Other; "W3 Row")
        {
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Other ' + Format(Other.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeSecondOnly.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89900 "RPT ReqShape No Item"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
        dataitem(Other; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Other ' + Format(Other.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeNoItem.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89901 "RPT ReqShape Inner Only"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            
        dataitem(Child; "W3 Row")
        {
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Child ' + Format(Child.Id));
            end;
        }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeInnerOnly.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89902 "RPT ReqShape Inner Empty"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Id) { }
        dataitem(Child; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Child ' + Format(Child.Id));
            end;
        }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeInnerEmpty.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89903 "RPT ReqShape First Quit"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            column(C; Col('c')) { }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
                CurrReport.Quit();
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeFirstQuit.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89904 "RPT ReqShape Inner Only Empty"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            
        dataitem(Child; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Child ' + Format(Child.Id));
            end;
        }
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeInnerOnlyEmpty.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89905 "RPT ReqShape Top Column Empty"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
        dataitem(Other; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            column(D; Id) { }
            trigger OnAfterGetRecord()
            begin
                Note('Other ' + Format(Other.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeTopColumnEmpty.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

report 89906 "RPT ReqShape No Row No Column"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;
    dataset
    {
        dataitem(Row; "W3 Row")
        {
            DataItemTableView = where(Id = const(99));
            
            trigger OnAfterGetRecord()
            begin
                Note('Row ' + Format(Row.Id));
            end;
        }
    }
    requestpage
    {
        layout { area(Content) { field(NumCtl; Num) { ApplicationArea = All; } } }
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(Log.Query(CloseAction));
        end;
    }
    rendering { layout(Main) { Type = Word; LayoutFile = './_fixtures/layouts/RPTReqShapeNoRowNoColumn.docx'; } }

    trigger OnPreReport()
    begin
        Note('pre');
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Log: Codeunit "RPT ReqShape Log";
        Num: Integer;

    procedure Note(What: Text)
    begin
        Log.Add(What + '=' + Format(CurrReport.Preview()));
    end;

    procedure Col(What: Text): Integer
    begin
        Note('column ' + What);
        exit(Num);
    end;
}

codeunit 89912 "RPT ReqShape Start"
{
    trigger OnRun()
    begin
        Report.Run(Report::"RPT ReqShape Main");
    end;
}
