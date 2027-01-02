// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Objects of ClearAllWalkReportTests.al: a report with an Integer global, and two stores without a temporary record that
// hold a report variable (one alone, one in an array of two) and an Integer.

report 62690 "CTZ Walk Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Num += 100;
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure GetNum(): Integer
    begin
        exit(Num);
    end;

    var
        Num: Integer;
}

codeunit 62000 "CTZ Walk Report Store"
{
    var
        Rep: Report "CTZ Walk Report";
        Num: Integer;

    procedure Prime()
    begin
        Num := 3;
    end;

    procedure UseProcedure()
    begin
        Rep.SetNum(5);
    end;

    procedure UseRequestPage()
    begin
        Rep.SetNum(5);
        Rep.UseRequestPage(false);
    end;

    procedure UseRun()
    begin
        Rep.SetNum(5);
        Rep.Run();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1 report=%2', Num, Rep.GetNum()));
    end;
}

codeunit 62001 "CTZ Walk Report Array Store"
{
    var
        Reps: array[2] of Report "CTZ Walk Report";
        Num: Integer;

    procedure Prime()
    begin
        Num := 3;
    end;

    procedure UseProcedure()
    begin
        Reps[1].SetNum(5);
        Reps[2].SetNum(6);
    end;

    procedure UseRequestPage()
    begin
        UseProcedure();
        Reps[1].UseRequestPage(false);
        Reps[2].UseRequestPage(false);
    end;

    procedure UseRun()
    begin
        UseProcedure();
        Reps[1].Run();
        Reps[2].Run();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1 first=%2 second=%3', Num, Reps[1].GetNum(), Reps[2].GetNum()));
    end;
}
