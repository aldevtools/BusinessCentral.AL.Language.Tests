// The objects of codeunits "RPT SVS Group NoPage Tests", "RPT SVS Group Page Tests" and "RPT SVS Group SaveAs Tests": one
// table, and for each codeunit its own SingleInstance log and two SaveValues reports that differ only in ProcessingOnly.
// Each report logs the filter group and the filters OnPreDataItem sees.
// Generated from cells measured on a real Business Central 28.5 (BC on Linux). Each expected value is the text that build
// logged for the data item of this report.
table 88186 "RPT SVS Group Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

codeunit 88186 "RPT SVS Group Log"
{
    SingleInstance = true;

    var
        Events: Text;
        InitWhat: Text;
        PreWhat: Text;
        OpenWhat: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;

    procedure Code(NewInit: Text; NewPre: Text)
    begin
        InitWhat := NewInit;
        PreWhat := NewPre;
        OpenWhat := '';
    end;

    procedure AtInit(): Text
    begin
        exit(InitWhat);
    end;

    procedure SetOpen(NewOpen: Text)
    begin
        OpenWhat := NewOpen;
    end;

    procedure AtOpen(): Text
    begin
        exit(OpenWhat);
    end;

    procedure AtPre(): Text
    begin
        exit(PreWhat);
    end;
}

report 88186 "RPT SVS Group Processing"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Group Row")
        {
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('A pre group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
                SetRange("No.", 4, 6);
                Log.Add('A set group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('a' + Format("No."));
            end;

            trigger OnPostDataItem()
            var
                No: Integer;
            begin
                for No := 0 to 4 do begin
                    FilterGroup(No);
                    if GetFilters() <> '' then
                        Log.Add('A filters' + Format(No) + ' [' + GetFilters() + ']');
                end;
            end;
        }    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            SetItems(Log.AtOpen());
        end;
    }

    trigger OnInitReport()
    begin
        SetItems(Log.AtInit());
    end;

    trigger OnPreReport()
    begin
        if Log.AtPre() <> '' then
            Log.Add('prereport ' + Groups());
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Group Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'G':
                begin
                    ItemA.FilterGroup(2);
                end;
            'GS':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2);
                   
                end;
            'G3':
                begin
                    ItemA.FilterGroup(3);
                end;
            'G0':
                begin
                    ItemA.FilterGroup(0);
                end;
        end;
    end;

    procedure Groups(): Text
    begin
        exit(Format(ItemA.FilterGroup()) + '[' + ItemA.GetFilters() + ']');
    end;
}

report 88187 "RPT SVS Group Dataset"
{
    DefaultLayout = RDLC;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Group Row")
        {
            RequestFilterFields = "No.";
            column(No_A; "No.") { }
            trigger OnPreDataItem()
            begin
                Log.Add('A pre group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
                SetRange("No.", 4, 6);
                Log.Add('A set group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('a' + Format("No."));
            end;

            trigger OnPostDataItem()
            var
                No: Integer;
            begin
                for No := 0 to 4 do begin
                    FilterGroup(No);
                    if GetFilters() <> '' then
                        Log.Add('A filters' + Format(No) + ' [' + GetFilters() + ']');
                end;
            end;
        }    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            SetItems(Log.AtOpen());
        end;
    }

    trigger OnInitReport()
    begin
        SetItems(Log.AtInit());
    end;

    trigger OnPreReport()
    begin
        if Log.AtPre() <> '' then
            Log.Add('prereport ' + Groups());
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Group Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'G':
                begin
                    ItemA.FilterGroup(2);
                end;
            'GS':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2);
                   
                end;
            'G3':
                begin
                    ItemA.FilterGroup(3);
                end;
            'G0':
                begin
                    ItemA.FilterGroup(0);
                end;
        end;
    end;

    procedure Groups(): Text
    begin
        exit(Format(ItemA.FilterGroup()) + '[' + ItemA.GetFilters() + ']');
    end;
}

codeunit 88190 "RPT SVS Page Grp Log"
{
    SingleInstance = true;

    var
        Events: Text;
        InitWhat: Text;
        PreWhat: Text;
        OpenWhat: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;

    procedure Code(NewInit: Text; NewPre: Text)
    begin
        InitWhat := NewInit;
        PreWhat := NewPre;
        OpenWhat := '';
    end;

    procedure AtInit(): Text
    begin
        exit(InitWhat);
    end;

    procedure SetOpen(NewOpen: Text)
    begin
        OpenWhat := NewOpen;
    end;

    procedure AtOpen(): Text
    begin
        exit(OpenWhat);
    end;

    procedure AtPre(): Text
    begin
        exit(PreWhat);
    end;
}

report 88188 "RPT SVS Page Grp Processing"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Group Row")
        {
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('A pre group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
                SetRange("No.", 4, 6);
                Log.Add('A set group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('a' + Format("No."));
            end;

            trigger OnPostDataItem()
            var
                No: Integer;
            begin
                for No := 0 to 4 do begin
                    FilterGroup(No);
                    if GetFilters() <> '' then
                        Log.Add('A filters' + Format(No) + ' [' + GetFilters() + ']');
                end;
            end;
        }    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            SetItems(Log.AtOpen());
        end;
    }

    trigger OnInitReport()
    begin
        SetItems(Log.AtInit());
    end;

    trigger OnPreReport()
    begin
        if Log.AtPre() <> '' then
            Log.Add('prereport ' + Groups());
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Page Grp Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'G':
                begin
                    ItemA.FilterGroup(2);
                end;
            'GS':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2);
                   
                end;
            'G3':
                begin
                    ItemA.FilterGroup(3);
                end;
            'G0':
                begin
                    ItemA.FilterGroup(0);
                end;
        end;
    end;

    procedure Groups(): Text
    begin
        exit(Format(ItemA.FilterGroup()) + '[' + ItemA.GetFilters() + ']');
    end;
}

report 88189 "RPT SVS Page Grp Dataset"
{
    DefaultLayout = RDLC;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Group Row")
        {
            RequestFilterFields = "No.";
            column(No_A; "No.") { }
            trigger OnPreDataItem()
            begin
                Log.Add('A pre group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
                SetRange("No.", 4, 6);
                Log.Add('A set group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('a' + Format("No."));
            end;

            trigger OnPostDataItem()
            var
                No: Integer;
            begin
                for No := 0 to 4 do begin
                    FilterGroup(No);
                    if GetFilters() <> '' then
                        Log.Add('A filters' + Format(No) + ' [' + GetFilters() + ']');
                end;
            end;
        }    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            SetItems(Log.AtOpen());
        end;
    }

    trigger OnInitReport()
    begin
        SetItems(Log.AtInit());
    end;

    trigger OnPreReport()
    begin
        if Log.AtPre() <> '' then
            Log.Add('prereport ' + Groups());
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Page Grp Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'G':
                begin
                    ItemA.FilterGroup(2);
                end;
            'GS':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2);
                   
                end;
            'G3':
                begin
                    ItemA.FilterGroup(3);
                end;
            'G0':
                begin
                    ItemA.FilterGroup(0);
                end;
        end;
    end;

    procedure Groups(): Text
    begin
        exit(Format(ItemA.FilterGroup()) + '[' + ItemA.GetFilters() + ']');
    end;
}

codeunit 88191 "RPT SVS Save Grp Log"
{
    SingleInstance = true;

    var
        Events: Text;
        InitWhat: Text;
        PreWhat: Text;
        OpenWhat: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;

    procedure Code(NewInit: Text; NewPre: Text)
    begin
        InitWhat := NewInit;
        PreWhat := NewPre;
        OpenWhat := '';
    end;

    procedure AtInit(): Text
    begin
        exit(InitWhat);
    end;

    procedure SetOpen(NewOpen: Text)
    begin
        OpenWhat := NewOpen;
    end;

    procedure AtOpen(): Text
    begin
        exit(OpenWhat);
    end;

    procedure AtPre(): Text
    begin
        exit(PreWhat);
    end;
}

report 88190 "RPT SVS Save Grp Processing"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Group Row")
        {
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('A pre group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
                SetRange("No.", 4, 6);
                Log.Add('A set group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('a' + Format("No."));
            end;

            trigger OnPostDataItem()
            var
                No: Integer;
            begin
                for No := 0 to 4 do begin
                    FilterGroup(No);
                    if GetFilters() <> '' then
                        Log.Add('A filters' + Format(No) + ' [' + GetFilters() + ']');
                end;
            end;
        }    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            SetItems(Log.AtOpen());
        end;
    }

    trigger OnInitReport()
    begin
        SetItems(Log.AtInit());
    end;

    trigger OnPreReport()
    begin
        if Log.AtPre() <> '' then
            Log.Add('prereport ' + Groups());
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Save Grp Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'G':
                begin
                    ItemA.FilterGroup(2);
                end;
            'GS':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2);
                   
                end;
            'G3':
                begin
                    ItemA.FilterGroup(3);
                end;
            'G0':
                begin
                    ItemA.FilterGroup(0);
                end;
        end;
    end;

    procedure Groups(): Text
    begin
        exit(Format(ItemA.FilterGroup()) + '[' + ItemA.GetFilters() + ']');
    end;
}

report 88191 "RPT SVS Save Grp Dataset"
{
    DefaultLayout = RDLC;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Group Row")
        {
            RequestFilterFields = "No.";
            column(No_A; "No.") { }
            trigger OnPreDataItem()
            begin
                Log.Add('A pre group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
                SetRange("No.", 4, 6);
                Log.Add('A set group ' + Format(FilterGroup()) + ' [' + GetFilters() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('a' + Format("No."));
            end;

            trigger OnPostDataItem()
            var
                No: Integer;
            begin
                for No := 0 to 4 do begin
                    FilterGroup(No);
                    if GetFilters() <> '' then
                        Log.Add('A filters' + Format(No) + ' [' + GetFilters() + ']');
                end;
            end;
        }    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            SetItems(Log.AtOpen());
        end;
    }

    trigger OnInitReport()
    begin
        SetItems(Log.AtInit());
    end;

    trigger OnPreReport()
    begin
        if Log.AtPre() <> '' then
            Log.Add('prereport ' + Groups());
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Save Grp Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'G':
                begin
                    ItemA.FilterGroup(2);
                end;
            'GS':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2);
                   
                end;
            'G3':
                begin
                    ItemA.FilterGroup(3);
                end;
            'G0':
                begin
                    ItemA.FilterGroup(0);
                end;
        end;
    end;

    procedure Groups(): Text
    begin
        exit(Format(ItemA.FilterGroup()) + '[' + ItemA.GetFilters() + ']');
    end;
}
