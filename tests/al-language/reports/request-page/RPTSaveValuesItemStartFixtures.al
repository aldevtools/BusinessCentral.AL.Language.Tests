// The objects of codeunit "RPT SVS Item Start Tests": three tables with the same rows, a log, and two SaveValues reports that
// differ only in ProcessingOnly. Each report logs, per data item, the view OnPreDataItem sees and the rows it reads.
// Generated from cells measured on a real Business Central 28.5 (build 28.5.54976.60419, BC on Linux). Each expected value
// is the text that build logged.
table 88170 "RPT SVS Item Row A"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Qty; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

table 88171 "RPT SVS Item Row B"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Qty; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

table 88172 "RPT SVS Item Row C"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Qty; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

codeunit 88184 "RPT SVS Item Log"
{
    SingleInstance = true;

    var
        Events: Text;
        InitWhat: Text;
        OpenWhat: Text;
        PreWhat: Text;

    procedure Add(Entry: Text)
    begin
        Events += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Events;
        Events := '';
    end;

    procedure Code(NewInit: Text; NewOpen: Text; NewPre: Text)
    begin
        InitWhat := NewInit;
        OpenWhat := NewOpen;
        PreWhat := NewPre;
    end;

    procedure AtInit(): Text
    begin
        exit(InitWhat);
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

report 88173 "RPT SVS Item Processing"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Item Row A")
        {
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('A ' + GetView(false) + MarkText(MarkedOnly()));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('a' + Format("No.") + '*')
                else
                    Log.Add('a' + Format("No."));
            end;
        }
        dataitem(ItemB; "RPT SVS Item Row B")
        {
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('B ' + GetView(false) + MarkText(MarkedOnly()));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('b' + Format("No.") + '*')
                else
                    Log.Add('b' + Format("No."));
            end;
        }
        dataitem(ItemC; "RPT SVS Item Row C")
        {
            DataItemTableView = sorting(Grp) where("No." = filter(<> 5));
            RequestFilterFields = "No.";
            trigger OnPreDataItem()
            begin
                Log.Add('C ' + GetView(false) + MarkText(MarkedOnly()));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('c' + Format("No.") + '*')
                else
                    Log.Add('c' + Format("No."));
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
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Item Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'SR':
                begin
                    ItemA.SetRange("No.", 2, 4);
                    ItemC.SetRange("No.", 2, 4);
                end;
            'SRC':
                begin
                    ItemA.SetRange("No.", 2, 4); ItemA.SetRange("No.");
                    ItemC.SetRange("No.", 2, 4); ItemC.SetRange("No.");
                end;
            'SG':
                begin
                    ItemA.SetRange(Grp, 2);
                    ItemC.SetRange(Grp, 2);
                end;
            'G2':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2); ItemA.FilterGroup(0);
                    ItemC.FilterGroup(2); ItemC.SetRange(Grp, 2); ItemC.FilterGroup(0);
                end;
            'KG':
                begin
                    ItemA.SetCurrentKey(Grp);
                    ItemC.SetCurrentKey(Grp);
                end;
            'KQ':
                begin
                    ItemA.SetCurrentKey(Qty);
                    ItemC.SetCurrentKey(Qty);
                end;
            'AD':
                begin
                    ItemA.Ascending(false);
                    ItemC.Ascending(false);
                end;
            'AA':
                begin
                    ItemA.Ascending(true);
                    ItemC.Ascending(true);
                end;
            'KGD':
                begin
                    ItemA.SetCurrentKey(Grp); ItemA.Ascending(false);
                    ItemC.SetCurrentKey(Grp); ItemC.Ascending(false);
                end;
            'SV':
                begin
                    ItemA.SetView('SORTING(Grp) ORDER(Descending) WHERE("No."=FILTER(2..4))');
                    ItemC.SetView('SORTING(Grp) ORDER(Descending) WHERE("No."=FILTER(2..4))');
                end;
            'RS':
                begin
                    ItemA.Reset();
                    ItemC.Reset();
                end;
            'SP':
                begin
                    ItemA.SetAscending("No.", false);
                    ItemC.SetAscending("No.", false);
                end;
            'MM':
                begin
                    ItemA.Get(2); ItemA.Mark(true); ItemA.Get(4); ItemA.Mark(true); ItemA.MarkedOnly(true);
                    ItemC.Get(2); ItemC.Mark(true); ItemC.Get(4); ItemC.Mark(true); ItemC.MarkedOnly(true);
                end;
            'MK':
                begin
                    ItemA.Get(2); ItemA.Mark(true); ItemA.Get(4); ItemA.Mark(true);
                    ItemC.Get(2); ItemC.Mark(true); ItemC.Get(4); ItemC.Mark(true);
                end;
            'G2B':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange("No.", 1, 3); ItemA.FilterGroup(0);
                    ItemC.FilterGroup(2); ItemC.SetRange("No.", 1, 3); ItemC.FilterGroup(0);
                end;
        end;
    end;

    local procedure MarkText(Only: Boolean): Text
    begin
        if Only then
            exit(' MO');
    end;
}

report 88174 "RPT SVS Item Dataset"
{
    DefaultLayout = RDLC;
    UsageCategory = None;

    dataset
    {
        dataitem(ItemA; "RPT SVS Item Row A")
        {
            RequestFilterFields = "No.";
            column(No_A; "No.") { }
            trigger OnPreDataItem()
            begin
                Log.Add('A ' + GetView(false) + MarkText(MarkedOnly()));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('a' + Format("No.") + '*')
                else
                    Log.Add('a' + Format("No."));
            end;
        }
        dataitem(ItemB; "RPT SVS Item Row B")
        {
            RequestFilterFields = "No.";
            column(No_B; "No.") { }
            trigger OnPreDataItem()
            begin
                Log.Add('B ' + GetView(false) + MarkText(MarkedOnly()));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('b' + Format("No.") + '*')
                else
                    Log.Add('b' + Format("No."));
            end;
        }
        dataitem(ItemC; "RPT SVS Item Row C")
        {
            DataItemTableView = sorting(Grp) where("No." = filter(<> 5));
            RequestFilterFields = "No.";
            column(No_C; "No.") { }
            trigger OnPreDataItem()
            begin
                Log.Add('C ' + GetView(false) + MarkText(MarkedOnly()));
            end;

            trigger OnAfterGetRecord()
            begin
                if Mark() then
                    Log.Add('c' + Format("No.") + '*')
                else
                    Log.Add('c' + Format("No."));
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
        SetItems(Log.AtPre());
    end;

    var
        Log: Codeunit "RPT SVS Item Log";
        Qty: Integer;

    procedure SetItems(What: Text)
    begin
        case What of
            'SR':
                begin
                    ItemA.SetRange("No.", 2, 4);
                    ItemC.SetRange("No.", 2, 4);
                end;
            'SRC':
                begin
                    ItemA.SetRange("No.", 2, 4); ItemA.SetRange("No.");
                    ItemC.SetRange("No.", 2, 4); ItemC.SetRange("No.");
                end;
            'SG':
                begin
                    ItemA.SetRange(Grp, 2);
                    ItemC.SetRange(Grp, 2);
                end;
            'G2':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange(Grp, 2); ItemA.FilterGroup(0);
                    ItemC.FilterGroup(2); ItemC.SetRange(Grp, 2); ItemC.FilterGroup(0);
                end;
            'KG':
                begin
                    ItemA.SetCurrentKey(Grp);
                    ItemC.SetCurrentKey(Grp);
                end;
            'KQ':
                begin
                    ItemA.SetCurrentKey(Qty);
                    ItemC.SetCurrentKey(Qty);
                end;
            'AD':
                begin
                    ItemA.Ascending(false);
                    ItemC.Ascending(false);
                end;
            'AA':
                begin
                    ItemA.Ascending(true);
                    ItemC.Ascending(true);
                end;
            'KGD':
                begin
                    ItemA.SetCurrentKey(Grp); ItemA.Ascending(false);
                    ItemC.SetCurrentKey(Grp); ItemC.Ascending(false);
                end;
            'SV':
                begin
                    ItemA.SetView('SORTING(Grp) ORDER(Descending) WHERE("No."=FILTER(2..4))');
                    ItemC.SetView('SORTING(Grp) ORDER(Descending) WHERE("No."=FILTER(2..4))');
                end;
            'RS':
                begin
                    ItemA.Reset();
                    ItemC.Reset();
                end;
            'SP':
                begin
                    ItemA.SetAscending("No.", false);
                    ItemC.SetAscending("No.", false);
                end;
            'MM':
                begin
                    ItemA.Get(2); ItemA.Mark(true); ItemA.Get(4); ItemA.Mark(true); ItemA.MarkedOnly(true);
                    ItemC.Get(2); ItemC.Mark(true); ItemC.Get(4); ItemC.Mark(true); ItemC.MarkedOnly(true);
                end;
            'MK':
                begin
                    ItemA.Get(2); ItemA.Mark(true); ItemA.Get(4); ItemA.Mark(true);
                    ItemC.Get(2); ItemC.Mark(true); ItemC.Get(4); ItemC.Mark(true);
                end;
            'G2B':
                begin
                    ItemA.FilterGroup(2); ItemA.SetRange("No.", 1, 3); ItemA.FilterGroup(0);
                    ItemC.FilterGroup(2); ItemC.SetRange("No.", 1, 3); ItemC.FilterGroup(0);
                end;
        end;
    end;

    local procedure MarkText(Only: Boolean): Text
    begin
        if Only then
            exit(' MO');
    end;
}
