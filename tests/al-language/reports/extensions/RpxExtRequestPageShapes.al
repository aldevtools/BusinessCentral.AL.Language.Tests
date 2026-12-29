// Request page of a report with a report extension (al-runner issues 10580 and 6924): one app.
// Matrix: what the extension request page triggers do, what OnValidate of a request page field does, data item triggers and
// request page procedures of the extension. Each test logs the order of the triggers and the values they saw.
// local object: every report, extension, log codeunit and table below is under test; one set per case, so that no case sees
// the saved request page values or the log of another one.
// Scope: in-scope (Cloud-compatible)
// BC versions: 27 to 29 (CI matrix)
// Measured on BC 28.5: every expected string is what BC raised for the same objects.

table 74202 "RPX Trace6"
{
    fields
    {
        field(1; Seq; Integer)
        {
            AutoIncrement = true;
        }
        field(2; Line; Text[250]) { }
    }
    keys
    {
        key(PK; Seq) { }
    }
}
codeunit 74203 "RPX L6"
{
    SingleInstance = true;
    var
        Lines: List of [Text];
        AlsoToTable: Boolean;
        Count: Integer;
    procedure WriteTable(On: Boolean)
    begin
        AlsoToTable := On;
    end;
    procedure Add(Line: Text)
    var
        Entry: Record "RPX Trace6";
    begin
        Lines.Add(Line);
        if AlsoToTable then
        begin
            Entry.Line := CopyStr(Line, 1, MaxStrLen(Entry.Line));
            Entry.Insert();
        end;
    end;
    procedure Take() Result: Text
    var
        Line: Text;
    begin
        foreach Line in Lines do Result += Line + ';';
        Clear(Lines);
    end;
}

report 74200 "RPX R6"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L6";
        Opt: Boolean;
}

reportextension 74203 "RPX E6" extends "RPX R6"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L6";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L6";
        Note: Text;
        Flag: Boolean;
}

codeunit 85200 "RPX T6 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L6";

    // CLAIM: a log codeunit that also writes each line to a table records the same order.
    [Test]
    [HandlerFunctions('H6')]
    procedure Report_RequestPage_SharedTraceWrittenToTable()
    var
        Rep: Report "RPX R6";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        L.WriteTable(true);
        Report.RunModal(Report::"RPX R6", true);
        Assert.AreEqual('log=base open;ext open;base validate;ext after;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H6(var RP: TestRequestPage "RPX R6")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

table 74204 "RPX Trace7"
{
    fields
    {
        field(1; Seq; Integer)
        {
            AutoIncrement = true;
        }
        field(2; Line; Text[250]) { }
    }
    keys
    {
        key(PK; Seq) { }
    }
}
codeunit 74209 "RPX L7"
{
    SingleInstance = true;
    var
        Lines: List of [Text];
        AlsoToTable: Boolean;
        Count: Integer;
    procedure WriteTable(On: Boolean)
    begin
        AlsoToTable := On;
    end;
    procedure Add(Line: Text)
    var
        Entry: Record "RPX Trace7";
    begin
        Lines.Add(Line);
        Count += 1;
        if AlsoToTable then
        begin
            Entry.Line := CopyStr(Line, 1, MaxStrLen(Entry.Line));
            Entry.Insert();
        end;
    end;
    procedure Take() Result: Text
    var
        Line: Text;
    begin
        foreach Line in Lines do Result += Line + ';';
        Clear(Lines);
    end;
}

report 74201 "RPX R7"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L7";
        Opt: Boolean;
}

reportextension 74204 "RPX E7" extends "RPX R7"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L7";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L7";
        Note: Text;
        Flag: Boolean;
}

codeunit 85201 "RPX T7 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L7";

    // CLAIM: a log procedure with a second statement records the same order.
    [Test]
    [HandlerFunctions('H7')]
    procedure Report_RequestPage_AddBodyCounts()
    var
        Rep: Report "RPX R7";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R7", true);
        Assert.AreEqual('log=base open;ext open;base validate;ext after;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H7(var RP: TestRequestPage "RPX R7")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74213 "RPX L8"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74202 "RPX R8"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L8";
        Opt: Boolean;
}

reportextension 74205 "RPX E8" extends "RPX R8"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            Flag := true;
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L8";
        Note: Text;
        Flag: Boolean;
}

codeunit 85202 "RPX T8 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L8";

    // CLAIM: an OnOpenPage of the extension that only sets an extension variable.
    [Test]
    [HandlerFunctions('H8')]
    procedure Report_RequestPage_ExtOpenPageWritesExtVar()
    var
        Rep: Report "RPX R8";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R8", true);
        Assert.AreEqual('log=base open;base validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H8(var RP: TestRequestPage "RPX R8")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74215 "RPX L9"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74203 "RPX R9"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L9";
        Opt: Boolean;
}

reportextension 74206 "RPX E9" extends "RPX R9"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add(UpperCase('x'));
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L9";
        Note: Text;
        Flag: Boolean;
}

codeunit 85203 "RPX T9 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L9";

    // CLAIM: an OnOpenPage of the extension that logs the result of a built-in runs after the base one.
    [Test]
    [HandlerFunctions('H9')]
    procedure Report_RequestPage_ExtOpenPageCallsBuiltin()
    var
        Rep: Report "RPX R9";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R9", true);
        Assert.AreEqual('log=base open;X;base validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H9(var RP: TestRequestPage "RPX R9")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74220 "RPX L10"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74204 "RPX R10"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L10";
        Opt: Boolean;
}

reportextension 74207 "RPX E10" extends "RPX R10"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add(Note);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L10";
        Note: Text;
        Flag: Boolean;
}

codeunit 85204 "RPX T10 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L10";

    // CLAIM: an OnOpenPage of the extension reads its own variable as empty.
    [Test]
    [HandlerFunctions('H10')]
    procedure Report_RequestPage_ExtOpenPageReadsExtVar()
    var
        Rep: Report "RPX R10";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R10", true);
        Assert.AreEqual('log=base open;;base validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H10(var RP: TestRequestPage "RPX R10")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74221 "RPX L11"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74205 "RPX R11"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L11";
        Opt: Boolean;
}

reportextension 74208 "RPX E11" extends "RPX R11"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            SetNote('x');
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L11";
        Note: Text;
        Flag: Boolean;
}

codeunit 85206 "RPX T11 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L11";

    // CLAIM: a value set by an extension procedure in OnOpenPage reaches OnPreReport.
    [Test]
    [HandlerFunctions('H11')]
    procedure Report_RequestPage_ExtOpenPageCallsExtProcedure()
    var
        Rep: Report "RPX R11";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R11", true);
        Assert.AreEqual('log=base open;base validate;base pre;ext pre note=x; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H11(var RP: TestRequestPage "RPX R11")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74229 "RPX L12"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74206 "RPX R12"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L12";
        Opt: Boolean;
}

reportextension 74209 "RPX E12" extends "RPX R12"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(true);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L12";
        Note: Text;
        Flag: Boolean;
}

codeunit 85207 "RPX T12 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L12";

    // CLAIM: an OnQueryClosePage of the extension answering true lets the report run.
    [Test]
    [HandlerFunctions('H12')]
    procedure Report_RequestPage_ExtQueryClosePage()
    var
        Rep: Report "RPX R12";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R12", true);
        Assert.AreEqual('log=base open;base validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H12(var RP: TestRequestPage "RPX R12")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74230 "RPX L13"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74207 "RPX R13"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L13";
        Opt: Boolean;
}

reportextension 74213 "RPX E13" extends "RPX R13"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(X; Note)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        EL.Add('v');
                    end;
                }
            }
        }
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L13";
        Note: Text;
        Flag: Boolean;
}

codeunit 85208 "RPX T13 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L13";

    // CLAIM: a trigger on a field the extension adds does not fire when the field is not set.
    [Test]
    [HandlerFunctions('H13')]
    procedure Report_RequestPage_ExtAddedFieldWithTrigger()
    var
        Rep: Report "RPX R13";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R13", true);
        Assert.AreEqual('log=base open;base validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H13(var RP: TestRequestPage "RPX R13")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74232 "RPX L14"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74208 "RPX R14"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L14";
        Opt: Boolean;
}

reportextension 74214 "RPX E14" extends "RPX R14"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Notify();
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L14";
        Note: Text;
        Flag: Boolean;
}

codeunit 85209 "RPX T14 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L14";

    // CLAIM: a Message from the OnOpenPage of the extension reaches the message handler.
    [Test]
    [HandlerFunctions('H14,M14')]
    procedure Report_RequestPage_ExtOpenPageRaisesMessage()
    var
        Rep: Report "RPX R14";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R14", true);
        Assert.AreEqual('log=base open;base validate;base pre;ext pre note=; h=msg=n; got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H14(var RP: TestRequestPage "RPX R14")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
    [MessageHandler]
    procedure M14(Msg: Text[1024])
    begin
        H += 'msg=' + Msg + ';';
    end;
}

codeunit 74234 "RPX L15"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74209 "RPX R15"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L15";
        Opt: Boolean;
}

reportextension 74215 "RPX E15" extends "RPX R15"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Put('x');
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L15";
        Note: Text;
        Flag: Boolean;
}

codeunit 85210 "RPX T15 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L15";

    // CLAIM: an OnOpenPage of the extension that overwrites the log runs after the base one.
    [Test]
    [HandlerFunctions('H15')]
    procedure Report_RequestPage_ExtOpenPageReplacesLog()
    var
        Rep: Report "RPX R15";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R15", true);
        Assert.AreEqual('log=xbase validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H15(var RP: TestRequestPage "RPX R15")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74235 "RPX L16"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74210 "RPX R16"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L16";
        Opt: Boolean;
}

reportextension 74216 "RPX E16" extends "RPX R16"
{
    requestpage
    {
        trigger OnOpenPage()
        begin
            P('x');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L16";
        begin
            Lg.Put(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L16";
        Note: Text;
        Flag: Boolean;
}

codeunit 85211 "RPX T16 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L16";

    // CLAIM: a local request page procedure of the extension overwrites the log.
    [Test]
    [HandlerFunctions('H16')]
    procedure Report_RequestPage_ExtOpenPageLocalProcedureReplacesLog()
    var
        Rep: Report "RPX R16";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R16", true);
        Assert.AreEqual('log=xbase validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H16(var RP: TestRequestPage "RPX R16")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74236 "RPX L17"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74211 "RPX R17"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L17";
        Opt: Boolean;
}

reportextension 74217 "RPX E17" extends "RPX R17"
{
    requestpage
    {
        trigger OnOpenPage()
        var
            T: Text;
        begin
            P(T);
        end;
        local procedure P(var W: Text)
        begin
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L17";
        Note: Text;
        Flag: Boolean;
}

codeunit 85216 "RPX T17 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L17";

    // CLAIM: a local procedure with a var parameter in OnOpenPage changes no order.
    [Test]
    [HandlerFunctions('H17')]
    procedure Report_RequestPage_ExtOpenPageVarParameter()
    var
        Rep: Report "RPX R17";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R17", true);
        Assert.AreEqual('log=base open;base validate;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H17(var RP: TestRequestPage "RPX R17")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74237 "RPX L18"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74212 "RPX R18"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L18";
        Opt: Boolean;
}

reportextension 74218 "RPX E18" extends "RPX R18"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L18";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L18";
        Note: Text;
        Flag: Boolean;
}

codeunit 85217 "RPX T18 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L18";

    // CLAIM: SaveValues on the request page keeps the trigger order.
    [Test]
    [HandlerFunctions('H18')]
    procedure Report_RequestPage_SaveValuesOwnApp()
    var
        Rep: Report "RPX R18";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R18", true);
        Assert.AreEqual('log=base open;ext open;base validate;ext after;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H18(var RP: TestRequestPage "RPX R18")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74238 "RPX L19"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74213 "RPX R19"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Opt := false;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L19";
        Opt: Boolean;
}

reportextension 74219 "RPX E19" extends "RPX R19"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L19";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L19";
        Note: Text;
        Flag: Boolean;
}

codeunit 85218 "RPX T19 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L19";

    // CLAIM: an OnValidate that writes another value to its variable runs the extension OnAfterValidate twice.
    [Test]
    [HandlerFunctions('H19')]
    procedure Report_RequestPage_OnValidateWritesOtherValue()
    var
        Rep: Report "RPX R19";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R19", true);
        Assert.AreEqual('log=base open;ext open;ext after;ext after;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H19(var RP: TestRequestPage "RPX R19")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74239 "RPX L20"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74214 "RPX R20"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Notify();
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L20";
        Opt: Boolean;
}

reportextension 74224 "RPX E20" extends "RPX R20"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L20";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L20";
        Note: Text;
        Flag: Boolean;
}

codeunit 85219 "RPX T20 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L20";

    // CLAIM: a Message from OnValidate reaches the message handler once.
    [Test]
    [HandlerFunctions('H20,M20')]
    procedure Report_RequestPage_OnValidateRaisesMessage()
    var
        Rep: Report "RPX R20";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R20", true);
        Assert.AreEqual('log=base open;ext open;ext after;base pre;ext pre note=; h=msg=n; got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H20(var RP: TestRequestPage "RPX R20")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
    [MessageHandler]
    procedure M20(Msg: Text[1024])
    begin
        H += 'msg=' + Msg + ';';
    end;
}

codeunit 74242 "RPX L21"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74215 "RPX R21"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Put('x');
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L21";
        Opt: Boolean;
}

reportextension 74225 "RPX E21" extends "RPX R21"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L21";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L21";
        Note: Text;
        Flag: Boolean;
}

codeunit 85220 "RPX T21 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L21";

    // CLAIM: an OnValidate that overwrites the log runs before the extension OnAfterValidate.
    [Test]
    [HandlerFunctions('H21')]
    procedure Report_RequestPage_OnValidateReplacesLog()
    var
        Rep: Report "RPX R21";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R21", true);
        Assert.AreEqual('log=xext after;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H21(var RP: TestRequestPage "RPX R21")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

codeunit 74243 "RPX L22"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74216 "RPX R22"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        BP();
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
        local procedure BP()
        begin
            Opt := false;
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L22";
        Opt: Boolean;
}

reportextension 74226 "RPX E22" extends "RPX R22"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L22";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L22";
        Note: Text;
        Flag: Boolean;
}

codeunit 85221 "RPX T22 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L22";

    // CLAIM: a local procedure that writes another value has the same effect as a direct write.
    [Test]
    [HandlerFunctions('H22')]
    procedure Report_RequestPage_OnValidateProcedureWritesOtherValue()
    var
        Rep: Report "RPX R22";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R22", true);
        Assert.AreEqual('log=base open;ext open;ext after;ext after;base pre;ext pre note=; h= got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H22(var RP: TestRequestPage "RPX R22")
    begin
        RP.F1.SetValue(true);
        RP.OK().Invoke();
    end;
}

table 74205 "RPX T47"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[50]) { }
        field(3; Seen; Integer) { }
    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

report 74239 "RPX AR47"
{
    ProcessingOnly = true;
    UseRequestPage = true;
    dataset
    {
        dataitem(Account; "RPX T47")
        {
            trigger OnAfterGetRecord()
            begin
                Account.Seen += 1;
                Account.Modify();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(ShowAll; ShowAll) { }
                }
            }
        }
    }
    var
        ShowAll: Boolean;
}

reportextension 74315 "RPX AE47" extends "RPX AR47"
{
    dataset
    {
        modify(Account)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Account.Note := NoteText;
                Account.Modify();
            end;
        }
    }
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(NoteText; NoteText) { }
            }
        }
    }
    var
        NoteText: Text[50];
}

codeunit 85251 "RPX T47 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: the data item triggers and the added field of the extension with SaveValues.
    [Test]
    [HandlerFunctions('H47')]
    procedure Report_RequestPage_DataItemTriggerWithSaveValues()
    var
        A: Record "RPX T47";
        R: Report "RPX AR47";
        Got: Text;
    begin
        A.DeleteAll();
        A."No." := 'A';
        A.Insert();
        A."No." := 'B';
        A.Insert();
        Commit();
        ClearLastError();
        R.UseRequestPage(true);
        R.Run();
        A.Get('A');
        Got := 'A=' + A.Note + ',' + Format(A.Seen);
        A.Get('B');
        Assert.AreEqual('A=hello,1 B=hello,1 h=seen=; err=', StrSubstNo('%1 B=%2,%3 h=%4 err=%5', Got, A.Note, A.Seen, H, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H47(var P: TestRequestPage "RPX AR47")
    begin
        H += 'seen=' + P.NoteText.Value + ';';
        P.NoteText.SetValue('hello');
        P.OK().Invoke();
    end;
}

report 74240 "RPX PQ48"
{
    ProcessingOnly = true;
    UseRequestPage = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(MyField; MyOption)
                {
                    trigger OnValidate()
                    begin
                        MyProc();
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            MyProc();
        end;
    }
    var
        MyOption: Integer;
        BaseHits: Integer;
    local procedure MyProc()
    begin
        BaseHits += 100;
    end;
}

reportextension 74316 "RPX PQE48" extends "RPX PQ48"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(HitsField; Hits) { }
            }
            modify(MyField)
            {
                trigger OnAfterValidate()
                begin
                    MyProc();
                end;
            }
        }
        trigger OnOpenPage()
        begin
            MyProc();
        end;
        local procedure MyProc()
        begin
            Hits += 1;
        end;
    }
    local procedure MyProc()
    begin
        ExtHits += 1000;
    end;
    var
        Hits: Integer;
        ExtHits: Integer;
}

codeunit 85252 "RPX T48 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a request page procedure of the extension, the base one of the same name local.
    [Test]
    [HandlerFunctions('H48')]
    procedure Report_RequestPage_ExtProcedureWithLocalBaseProcedure()
    var
        R: Report "RPX PQ48";
    begin
        Commit();
        ClearLastError();
        R.UseRequestPage(true);
        R.Run();
        Assert.AreEqual('h=open=1;validate=2; err=', StrSubstNo('h=%1 err=%2', H, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H48(var P: TestRequestPage "RPX PQ48")
    begin
        H += 'open=' + P.HitsField.Value + ';';
        P.MyField.SetValue(5);
        H += 'validate=' + P.HitsField.Value + ';';
        P.OK().Invoke();
    end;
}

report 74241 "RPX PQ49"
{
    ProcessingOnly = true;
    UseRequestPage = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(MyField; MyOption)
                {
                    trigger OnValidate()
                    begin
                        MyProc();
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            MyProc();
        end;
    }
    var
        MyOption: Integer;
        BaseHits: Integer;
    procedure MyProc()
    begin
        BaseHits += 100;
    end;
}

reportextension 74317 "RPX PQE49" extends "RPX PQ49"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(HitsField; Hits) { }
            }
            modify(MyField)
            {
                trigger OnAfterValidate()
                begin
                    MyProc();
                end;
            }
        }
        trigger OnOpenPage()
        begin
            MyProc();
        end;
        local procedure MyProc()
        begin
            Hits += 1;
        end;
    }
    local procedure MyProc()
    begin
        ExtHits += 1000;
    end;
    var
        Hits: Integer;
        ExtHits: Integer;
}

codeunit 85255 "RPX T49 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a request page procedure of the extension, the base one of the same name public.
    [Test]
    [HandlerFunctions('H49')]
    procedure Report_RequestPage_ExtProcedureWithPublicBaseProcedure()
    var
        R: Report "RPX PQ49";
    begin
        Commit();
        ClearLastError();
        R.UseRequestPage(true);
        R.Run();
        Assert.AreEqual('h=open=1;validate=2; err=', StrSubstNo('h=%1 err=%2', H, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H49(var P: TestRequestPage "RPX PQ49")
    begin
        H += 'open=' + P.HitsField.Value + ';';
        P.MyField.SetValue(5);
        H += 'validate=' + P.HitsField.Value + ';';
        P.OK().Invoke();
    end;
}

codeunit 74271 "RPX L50"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74242 "RPX R50"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                        Opt := false;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L50";
        Opt: Boolean;
}

reportextension 74318 "RPX E50" extends "RPX R50"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L50";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L50";
        Note: Text;
        Flag: Boolean;
}

codeunit 85256 "RPX T50 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L50";

    // CLAIM: OnValidate and OnAfterValidate run twice when OnValidate writes another value.
    [Test]
    [HandlerFunctions('H50')]
    procedure Report_RequestPage_OnValidateLogsAndWritesOtherValue()
    var
        Rep: Report "RPX R50";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R50", true);
        Assert.AreEqual('log=base open;ext open;base validate;ext after;base validate;ext after;base pre;ext pre note=; h=No got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H50(var RP: TestRequestPage "RPX R50")
    begin
        RP.F1.SetValue(true);
        H := RP.F1.Value;
        RP.OK().Invoke();
    end;
}

codeunit 74273 "RPX L51"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74243 "RPX R51"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                        Opt := true;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L51";
        Opt: Boolean;
}

reportextension 74319 "RPX E51" extends "RPX R51"
{
    requestpage
    {
        layout
        {
            modify(F1)
            {
                trigger OnAfterValidate()
                begin
                    P('ext after');
                end;
            }
        }
        trigger OnOpenPage()
        begin
            P('ext open');
        end;
        local procedure P(W: Text)
        var
            Lg: Codeunit "RPX L51";
        begin
            Lg.Add(W);
        end;
    }
    trigger OnPreReport()
    begin
        EL.Add('ext pre note=' + Note);
    end;
    procedure SetNote(N: Text)
    begin
        Note := N;
    end;
    var
        EL: Codeunit "RPX L51";
        Note: Text;
        Flag: Boolean;
}

codeunit 85257 "RPX T51 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L51";

    // CLAIM: OnValidate runs once when it writes the value that was set.
    [Test]
    [HandlerFunctions('H51')]
    procedure Report_RequestPage_OnValidateLogsAndWritesSameValue()
    var
        Rep: Report "RPX R51";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R51", true);
        Assert.AreEqual('log=base open;ext open;base validate;ext after;base pre;ext pre note=; h=Yes got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H51(var RP: TestRequestPage "RPX R51")
    begin
        RP.F1.SetValue(true);
        H := RP.F1.Value;
        RP.OK().Invoke();
    end;
}

codeunit 74274 "RPX L52"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74244 "RPX R52"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                        Opt := false;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L52";
        Opt: Boolean;
}

codeunit 85259 "RPX T52 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L52";

    // CLAIM: without any extension OnValidate runs twice when it writes another value.
    [Test]
    [HandlerFunctions('H52')]
    procedure Report_RequestPage_NoExtOnValidateWritesOtherValue()
    var
        Rep: Report "RPX R52";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R52", true);
        Assert.AreEqual('log=base open;base validate;base validate;base pre; h=No got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H52(var RP: TestRequestPage "RPX R52")
    begin
        RP.F1.SetValue(true);
        H := RP.F1.Value;
        RP.OK().Invoke();
    end;
}

codeunit 74275 "RPX L53"
{
    SingleInstance = true;
    var
        E: Text;
    procedure Add(X: Text)
    begin
        E += X + ';';
    end;
    procedure Put(X: Text)
    begin
        E := X;
    end;
    procedure Notify()
    begin
        Message('n');
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := E;
        E := '';
        exit(R);
    end;
}

report 74245 "RPX R53"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        L.Add('base validate');
                        Opt := false;
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            L.Add('base open');
        end;
    }
    trigger OnPreReport()
    begin
        L.Add('base pre');
    end;
    var
        L: Codeunit "RPX L53";
        Opt: Boolean;
}

codeunit 85261 "RPX T53 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;
        L: Codeunit "RPX L53";

    // CLAIM: the second OnValidate run happens inside SetValue.
    [Test]
    [HandlerFunctions('H53')]
    procedure Report_RequestPage_NoExtOnValidateSecondRunBeforeSetValueReturns()
    var
        Rep: Report "RPX R53";
        Got: Text;
    begin
        L.Take();
        ClearLastError();
        Report.RunModal(Report::"RPX R53", true);
        Assert.AreEqual('log=base open;base validate;base validate;set;read;base pre; h=No got= err=', StrSubstNo('log=%1 h=%2 got=%3 err=%4', L.Take(), H, Got, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H53(var RP: TestRequestPage "RPX R53")
    begin
        RP.F1.SetValue(true);
        L.Add('set');
        H := RP.F1.Value;
        L.Add('read');
        RP.OK().Invoke();
    end;
}
