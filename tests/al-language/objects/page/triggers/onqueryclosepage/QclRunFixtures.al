// Fixtures for QclRunTests.al (test codeunit 99871 "QCL Run Tests"): reports 99870 to 99876 and report extension 99870. Each
// OnQueryClosePage of reports 99870 to 99875 answers No. The log codeunit "QCL R State" (99870) is SingleInstance and used
// only by test codeunit 99871.

codeunit 99870 "QCL R State"
{
    SingleInstance = true;

    var
        Trace: Text;
        Mode: Text;
        Path: Text;

    procedure Start(NewMode: Text; NewPath: Text)
    begin
        Trace := '';
        Mode := NewMode;
        Path := NewPath;
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure Log(): Text
    begin
        exit(Trace);
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure GetPath(): Text
    begin
        exit(Path);
    end;

    procedure Fmt(): Text
    begin
        exit(Format(1234.5) + ' ' + Format(20261231D) + ' G=' + Format(GlobalLanguage()));
    end;

    procedure GiveTrue(var Value: Boolean)
    begin
        Add('got=' + Format(Value));
        Value := true;
    end;
}

table 99870 "QCL R Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Code[10]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Name) { }
    }
}

table 99871 "QCL R Written"
{
    fields
    {
        field(1; Tag; Code[20]) { }
    }
    keys
    {
        key(PK; Tag) { Clustered = true; }
    }
}

report 99870 "QCL R Main"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "QCL R Row")
        {
            trigger OnPreDataItem()
            begin
                State.Add('PreItem f=' + Row.GetFilters() + ' k=' + Row.CurrentKey());
                Lang('PreItem');
                Filters('item');
            end;

            trigger OnAfterGetRecord()
            begin
                if (State.GetMode() = 'skip') and (Row.Id = 1) then begin
                    State.Add('skip1');
                    CurrReport.Skip();
                end;
                if (State.GetMode() = 'break') and (Row.Id = 2) then begin
                    State.Add('break2');
                    CurrReport.Break();
                end;
                if (State.GetMode() = 'quit') and (Row.Id = 2) then begin
                    State.Add('quit2');
                    CurrReport.Quit();
                end;
                State.Add('Rec' + Format(Row.Id));
                Lang('Rec');
            end;

            trigger OnPostDataItem()
            begin
                State.Add('PostItem');
            end;
        }
    }

    requestpage
    {
        SaveValues = false;

        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction));
            if State.GetMode() = 'closerange' then
                Row.SetRange(Id, 2);
            exit(false);
        end;
    }

    trigger OnInitReport()
    begin
        State.Add('Init');
    end;

    trigger OnPreReport()
    begin
        State.Add('Pre=' + Choice);
        Lang('Pre0');
        if State.GetMode() = 'currlang' then
            CurrReport.Language := 1031;
        if State.GetMode() = 'currregion' then
            CurrReport.FormatRegion := 'de-DE';
        Lang('Pre1');
        if State.GetMode() = 'choicepre' then
            Choice := 'changed';
        if State.GetMode() = 'quitpre' then begin
            State.Add('quitpre');
            CurrReport.Quit();
        end;
        Filters('pre');
    end;

    trigger OnPostReport()
    begin
        State.Add('Post=' + Choice);
        Lang('Post');
        Filters('post');
    end;

    var
        State: Codeunit "QCL R State";
        Choice: Text;

    local procedure Lang(Where: Text)
    begin
        if State.GetMode() in ['varlang', 'currlang', 'currregion'] then
            State.Add(Where + '[' + State.Fmt() + ' R=' + Format(CurrReport.Language()) + ' FR=' + CurrReport.FormatRegion() + ']');
    end;

    local procedure Filters(Where: Text)
    begin
        if State.GetMode() = 'fg0-' + Where then
            Row.SetRange(Id, 1);
        if State.GetMode() = 'fg2-' + Where then begin
            Row.FilterGroup(2);
            Row.SetRange(Id, 1);
            Row.FilterGroup(0);
        end;
        if State.GetMode() = 'key-' + Where then
            Row.SetCurrentKey(Name);
    end;
}

report 99871 "QCL R Region"
{
    ProcessingOnly = true;
    UsageCategory = None;
    FormatRegion = 'de-DE';

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction) + '[' + State.Fmt() + ']');
            exit(false);
        end;
    }

    trigger OnInitReport()
    begin
        State.Add('Init[' + State.Fmt() + ']');
    end;

    trigger OnPreReport()
    begin
        State.Add('Pre[' + State.Fmt() + ' FR=' + CurrReport.FormatRegion() + ']');
    end;

    trigger OnPostReport()
    begin
        State.Add('Post[' + State.Fmt() + ']');
    end;

    var
        State: Codeunit "QCL R State";
        Choice: Text;
}

report 99872 "QCL R Write None"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Written: Record "QCL R Written";
    begin
        State.Add('Pre');
        Written.Tag := 'W';
        Written.Insert();
        State.Add('wrote');
    end;

    var
        State: Codeunit "QCL R State";
        Choice: Text;
}

report 99873 "QCL R Write Update"
{
    ProcessingOnly = true;
    UsageCategory = None;
    TransactionType = Update;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Written: Record "QCL R Written";
    begin
        State.Add('Pre');
        Written.Tag := 'W';
        Written.Insert();
        State.Add('wrote');
    end;

    var
        State: Codeunit "QCL R State";
        Choice: Text;
}

report 99874 "QCL R Write NoLocks"
{
    ProcessingOnly = true;
    UsageCategory = None;
    TransactionType = UpdateNoLocks;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Written: Record "QCL R Written";
    begin
        State.Add('Pre');
        Written.Tag := 'W';
        Written.Insert();
        State.Add('wrote');
    end;

    var
        State: Codeunit "QCL R State";
        Choice: Text;
}

report 99875 "QCL R Write Snapshot"
{
    ProcessingOnly = true;
    UsageCategory = None;
    TransactionType = Snapshot;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Written: Record "QCL R Written";
    begin
        State.Add('Pre');
        Written.Tag := 'W';
        Written.Insert();
        State.Add('wrote');
    end;

    var
        State: Codeunit "QCL R State";
        Choice: Text;
}

report 99876 "QCL R Ext Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL R State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99870 "QCL R Ext Base Ext" extends "QCL R Ext Base"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL R State";
        begin
            State.Add('Q ' + Format(CloseAction));
            State.GiveTrue(Result);
        end;
    }
}
