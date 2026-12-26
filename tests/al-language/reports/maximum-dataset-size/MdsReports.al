// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - the reports of the maximum-dataset-size probe.
// BC versions: 27 - 29
// local object: each report needs its own MaximumDatasetSize and data item shape as compiled.

report 61905 "LT MDS Flat"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(R; "LT MDS Row")
        {
            column(RNo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preR');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrR');
                if Log.IsSkipped(Id) then
                    CurrReport.Skip();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postR');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61906 "LT MDS Zero"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 0;

    dataset
    {
        dataitem(R; "LT MDS Row")
        {
            column(RNo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preR');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrR');
                if Log.IsSkipped(Id) then
                    CurrReport.Skip();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postR');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61907 "LT MDS None"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(R; "LT MDS Row")
        {
            column(RNo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preR');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrR');
                if Log.IsSkipped(Id) then
                    CurrReport.Skip();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postR');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61908 "LT MDS Sib"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(A; "LT MDS Row")
        {
            column(ANo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preA');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrA');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postA');
            end;
        }
        dataitem(B; "LT MDS Row")
        {
            column(BNo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preB');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrB');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postB');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61909 "LT MDS Nest"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(P; "LT MDS Row")
        {
            column(PNo; Id) { }
        dataitem(C; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;
            column(CNo; LineNo) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preC');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrC');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postC');
            end;
        }

            trigger OnPreDataItem()
            begin
                Log.Add('preP');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrP');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postP');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61910 "LT MDS NestNoPCol"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(P; "LT MDS Row")
        {
        dataitem(C; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;
            column(CNo; LineNo) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preC');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrC');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postC');
            end;
        }

            trigger OnPreDataItem()
            begin
                Log.Add('preP');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrP');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postP');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61911 "LT MDS NoCol"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(R; "LT MDS Row")
        {

            trigger OnPreDataItem()
            begin
                Log.Add('preR');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrR');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postR');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61912 "LT MDS Int"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(I; Integer)
        {
            column(INo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preI');
                SetRange(Number, 1, Log.N());
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrI');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postI');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61913 "LT MDS Temp"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(T; "LT MDS Row")
        {
            UseTemporary = true;
            column(TNo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preT');
                for Idx := 1 to Log.N() do begin
                    T.Id := Idx;
                    T.Insert();
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrT');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postT');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
        Idx: Integer;
}

report 61914 "LT MDS Proc"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;
    ProcessingOnly = true;

    dataset
    {
        dataitem(R; "LT MDS Row")
        {
            column(RNo; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preR');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrR');
                if Log.IsSkipped(Id) then
                    CurrReport.Skip();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postR');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61915 "LT MDS ProcNoCol"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;
    ProcessingOnly = true;

    dataset
    {
        dataitem(R; "LT MDS Row")
        {

            trigger OnPreDataItem()
            begin
                Log.Add('preR');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrR');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postR');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61916 "LT MDS NestNoCCol"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(P; "LT MDS Row")
        {
            column(PNo; Id) { }
        dataitem(C; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;

            trigger OnPreDataItem()
            begin
                Log.Add('preC');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrC');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postC');
            end;
        }

            trigger OnPreDataItem()
            begin
                Log.Add('preP');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrP');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postP');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61917 "LT MDS TwoKids"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(P; "LT MDS Row")
        {
            column(PNo; Id) { }
        dataitem(C; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;
            column(CNo; LineNo) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preC');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrC');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postC');
            end;
        }
        dataitem(D; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;
            column(DNo; LineNo) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preD');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrD');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postD');
            end;
        }

            trigger OnPreDataItem()
            begin
                Log.Add('preP');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrP');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postP');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61918 "LT MDS OnlyDetail"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(P; "LT MDS Row")
        {
            PrintOnlyIfDetail = true;
            column(PNo; Id) { }
        dataitem(C; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;
            column(CNo; LineNo) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preC');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrC');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postC');
            end;
        }

            trigger OnPreDataItem()
            begin
                Log.Add('preP');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrP');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postP');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}

report 61919 "LT MDS ParentSkip"
{
    UsageCategory = None;
    UseRequestPage = false;
    MaximumDatasetSize = 2;

    dataset
    {
        dataitem(P; "LT MDS Row")
        {
            column(PNo; Id) { }
        dataitem(C; "LT MDS Child")
        {
            DataItemLink = ParentId = field(Id);
            DataItemLinkReference = P;
            column(CNo; LineNo) { }

            trigger OnPreDataItem()
            begin
                Log.Add('preC');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrC');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postC');
            end;
        }

            trigger OnPreDataItem()
            begin
                Log.Add('preP');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('agrP');
                if Log.IsSkipped(Id) then
                    CurrReport.Skip();
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('postP');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    var
        Side: Record "LT MDS Side";
    begin
        Log.Add('pre');
        if Log.WriteSide() then begin
            Side.Id := 2;
            Side.Insert();
        end;
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "LT MDS Log";
}
