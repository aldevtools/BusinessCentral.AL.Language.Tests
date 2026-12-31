// Area: a report data item and an XmlPort table element that have filters of their own while another variable holds a filter
//   in filter group 1. The value is the ids of the rows the object's OnAfterGetRecord saw.
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5: Flag = even, Tag = 6 - Id, Dec = Id,
//   Name = 'N' + Id.
// Test OwnFilter_: kind (Rep, Port) _ how: H = the object variable is handed a record with the filter (SetTableView),
//   P = the object sets the filter on its own record in OnPreDataItem / OnPreXmlItem.
//   Cell names: kind how _ set (B: Flag = true, D: Dec 3..5 in group 1; N: none) _ moment (Live: set; Back: set and removed
//   before the run) _ own filter (none; oth: Tag 2..4; same: Flag = true; opp: Flag = false; dsame: Dec 3..5; dopp: Dec 1..2)
//   _ its filter group (gm1 = -1, where "oth" is Tag = 3 or Name = N1 and the others add an OR arm on Tag).
//   A filter the cell sets in group 1 through the handed or own record is a write of the shared set.
// Test TableView_: the object declares DataItemTableView / SourceTableView (Sort: sorting only; Oth: Tag 2..4; FlagT, FlagF:
//   Flag = true, false; DecS, DecO: Dec 3..5, 1..2). Cell names: kind (F: no SetTableView, H: handed an unfiltered record)
//   _ view _ set _ moment (Never: no set).
// BC versions: 28.5 (two equal runs with a standalone app); checked in this form on 27.5, 28.5 and 29.0

table 63309 "REC FG1 R7 Par"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63330 "REC FG1 R7 Set"
{
    SingleInstance = true;

    var
        Seen: Text;
        Calls: Integer;
        Skips: Integer;

    procedure Reset()
    begin
        ResetRows(5);
    end;

    procedure ResetRows(RowCount: Integer)
    var
        R: Record "REC FG1 G1 Row";
        P: Record "REC FG1 R7 Par";
        I: Integer;
    begin
        Act('clear');
        R.Reset();
        R.DeleteAll();
        for I := 1 to RowCount do begin
            R.Init();
            R.Id := I;
            R.Flag := I mod 2 = 0;
            R.Tag := 6 - I;
            R.Dec := I;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
        P.DeleteAll();
        for I := 1 to 2 do begin
            P.Init();
            P.Id := I;
            P.Insert();
        end;
        Seen := '';
        Calls := 0;
        Skips := 0;
        Commit();
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure FirstRow(): Boolean
    begin
        Skips += 1;
        exit(Skips = 1);
    end;

    procedure Own(var R: Record "REC FG1 G1 Row"; G: Integer; V: Text)
    begin
        if V = '' then
            exit;
        R.FilterGroup(G);
        case V of
            'oth':
                if G = -1 then begin
                    R.SetRange(Tag, 3);
                    R.SetRange(Name, 'N1');
                end else
                    R.SetRange(Tag, 2, 4);
            'same':
                begin
                    R.SetRange(Flag, true);
                    if G = -1 then
                        R.SetRange(Tag, 3);
                end;
            'opp':
                begin
                    R.SetRange(Flag, false);
                    if G = -1 then
                        R.SetRange(Tag, 2);
                end;
            'dsame':
                begin
                    R.SetRange(Dec, 3, 5);
                    if G = -1 then
                        R.SetRange(Tag, 5);
                end;
            'dopp':
                begin
                    R.SetRange(Dec, 1, 2);
                    if G = -1 then
                        R.SetRange(Tag, 2);
                end;
        end;
        R.FilterGroup(0);
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        R: Record "REC FG1 G1 Row";
    begin
        R.FilterGroup(1);
        case What of
            'clear':
                begin
                    R.SetRange(Flag);
                    R.SetRange(Tag);
                    R.SetRange(Dec);
                    R.SetRange(Name);
                end;
            'flag':
                R.SetRange(Flag, true);
            'unflag':
                R.SetRange(Flag);
            'dec3':
                R.SetRange(Dec, 3);
            'dec13':
                R.SetRange(Dec, 1, 3);
            'dec35':
                R.SetRange(Dec, 3, 5);
            'undec':
                R.SetRange(Dec);
            'name3':
                R.SetRange(Name, 'N3');
            'noflag':
                R.SetRange(Flag, false);
            'tag1':
                R.SetRange(Tag, 1);
            'tag3':
                R.SetRange(Tag, 3);
            'tag5':
                R.SetRange(Tag, 5);
        end;
        R.FilterGroup(0);
    end;

    procedure Acts(List: Text)
    var
        Part: Text;
    begin
        foreach Part in List.Split(',') do
            if Part <> '' then
                Act(Part);
    end;
}

report 63308 "REC FG1 R7 Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Rows; "REC FG1 G1 Row")
        {
            trigger OnPreDataItem()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Own(Rows, OwnG, OwnV);
            end;

            trigger OnAfterGetRecord()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Add(Format(Rows.Id));
            end;
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

xmlport 63321 "REC FG1 R7 Port"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                fieldelement(Id; Rows.Id) { }
                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Own(Rows, OwnG, OwnV);
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Add(Format(Rows.Id));
                end;
            }
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

xmlport 63322 "REC FG1 R7 Port Sort"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                SourceTableView = sorting(Id);
                fieldelement(Id; Rows.Id) { }
                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Own(Rows, OwnG, OwnV);
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Add(Format(Rows.Id));
                end;
            }
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

report 63309 "REC FG1 R7 Rep Oth"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Rows; "REC FG1 G1 Row")
        {
            DataItemTableView = sorting(Id) where(Tag = filter(2 .. 4));
            trigger OnPreDataItem()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Own(Rows, OwnG, OwnV);
            end;

            trigger OnAfterGetRecord()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Add(Format(Rows.Id));
            end;
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

xmlport 63323 "REC FG1 R7 Port Oth"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                SourceTableView = sorting(Id) where(Tag = filter(2 .. 4));
                fieldelement(Id; Rows.Id) { }
                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Own(Rows, OwnG, OwnV);
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Add(Format(Rows.Id));
                end;
            }
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

report 63310 "REC FG1 R7 Rep FlagT"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Rows; "REC FG1 G1 Row")
        {
            DataItemTableView = sorting(Id) where(Flag = const(true));
            trigger OnPreDataItem()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Own(Rows, OwnG, OwnV);
            end;

            trigger OnAfterGetRecord()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Add(Format(Rows.Id));
            end;
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

report 63311 "REC FG1 R7 Rep FlagF"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Rows; "REC FG1 G1 Row")
        {
            DataItemTableView = sorting(Id) where(Flag = const(false));
            trigger OnPreDataItem()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Own(Rows, OwnG, OwnV);
            end;

            trigger OnAfterGetRecord()
            var
                S: Codeunit "REC FG1 R7 Set";
            begin
                S.Add(Format(Rows.Id));
            end;
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

xmlport 63324 "REC FG1 R7 Port FlagF"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                SourceTableView = sorting(Id) where(Flag = const(false));
                fieldelement(Id; Rows.Id) { }
                trigger OnPreXmlItem()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Own(Rows, OwnG, OwnV);
                end;

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R7 Set";
                begin
                    S.Add(Format(Rows.Id));
                end;
            }
        }
    }
    var
        OwnG: Integer;
        OwnV: Text;

    procedure Change(G: Integer; V: Text)
    begin
        OwnG := G;
        OwnV := V;
    end;
}

codeunit 63331 "REC FG1 R7 Reader Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OwnFilter_Rep_H()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'RepH_B_Live_oth_g0', RepOwn('flag', 'H', 0, 'oth', ''), '2 4 ');
        Check(Observer, 'RepH_B_Live_oth_gm1', RepOwn('flag', 'H', -1, 'oth', ''), '');
        Check(Observer, 'RepH_B_Back_opp_g0', RepOwn('flag', 'H', 0, 'opp', 'unflag'), '1 3 5 ');
        Check(Observer, 'RepH_B_Live_opp_g1', RepOwn('flag', 'H', 1, 'opp', ''), '1 3 5 ');
        Check(Observer, 'RepH_B_Back_opp_g1', RepOwn('flag', 'H', 1, 'opp', 'unflag'), '1 2 3 4 5 ');
        Check(Observer, 'RepH_B_Live_opp_g2', RepOwn('flag', 'H', 2, 'opp', ''), '');
        Check(Observer, 'RepH_B_Live_opp_gm1', RepOwn('flag', 'H', -1, 'opp', ''), '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure OwnFilter_Rep_P()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'RepP_D_Live_dopp_g0', RepOwn('dec35', 'P', 0, 'dopp', ''), '');
        Observer.Verify();
    end;

    [Test]
    procedure OwnFilter_Port_H()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'PortH_D_Live_dsame_g3', PortOwn('dec35', 'H', 3, 'dsame', ''), '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure OwnFilter_Port_P()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'PortP_B_Live_oth_gm1', PortOwn('flag', 'P', -1, 'oth', ''), '');
        Check(Observer, 'PortP_B_Live_same_gm1', PortOwn('flag', 'P', -1, 'same', ''), '2 4 ');
        Check(Observer, 'PortP_B_Live_opp_g1', PortOwn('flag', 'P', 1, 'opp', ''), '1 3 5 ');
        Check(Observer, 'PortP_B_Live_opp_g10', PortOwn('flag', 'P', 10, 'opp', ''), '');
        Check(Observer, 'PortP_B_Live_opp_gm1', PortOwn('flag', 'P', -1, 'opp', ''), '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure TableView_Rep()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'RepF_Oth_B_Live', RepOth('flag', false, ''), '2 4 ');
        Check(Observer, 'RepF_Oth_B_Back', RepOth('flag', false, 'unflag'), '2 3 4 ');
        Check(Observer, 'RepF_FlagF_B_Live', RepFlagF('flag', false, ''), '');
        Check(Observer, 'RepH_FlagT_B_Back', RepFlagT('flag', true, 'unflag'), '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure TableView_Port()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'PortF_FlagF_B_Live', PortFlagF('flag', false, ''), '');
        Check(Observer, 'PortF_FlagF_B_Back', PortFlagF('flag', false, 'unflag'), '1 3 5 ');
        Check(Observer, 'PortH_Sort_B_Live', PortSort('flag', true, ''), '2 4 ');
        Check(Observer, 'PortH_Oth_B_Live', PortOth('flag', true, ''), '2 4 ');
        Observer.Verify();
    end;

    local procedure RepOwn(Before: Text; How: Text; G: Integer; Own: Text; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 R7 Rep";
    begin
        S.Reset();
        if Before <> '' then
            S.Act(Before);
        if How = 'H' then begin
            S.Own(Row, G, Own);
            V.SetTableView(Row);
        end;
        if After <> '' then
            S.Act(After);
        if (How = 'P') and (Own <> '') then
            V.Change(G, Own);
        V.Run();
        exit(S.Result());
    end;

    local procedure PortOwn(Before: Text; How: Text; G: Integer; Own: Text; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 R7 Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        if Before <> '' then
            S.Act(Before);
        if How = 'H' then begin
            S.Own(Row, G, Own);
            V.SetTableView(Row);
        end;
        if After <> '' then
            S.Act(After);
        if (How = 'P') and (Own <> '') then
            V.Change(G, Own);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure RepOth(Before: Text; Handed: Boolean; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 R7 Rep Oth";
    begin
        S.Reset();
        if Before <> '' then
            S.Act(Before);
        if Handed then
            V.SetTableView(Row);
        if After <> '' then
            S.Act(After);
        V.Run();
        exit(S.Result());
    end;

    local procedure RepFlagT(Before: Text; Handed: Boolean; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 R7 Rep FlagT";
    begin
        S.Reset();
        if Before <> '' then
            S.Act(Before);
        if Handed then
            V.SetTableView(Row);
        if After <> '' then
            S.Act(After);
        V.Run();
        exit(S.Result());
    end;

    local procedure RepFlagF(Before: Text; Handed: Boolean; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 R7 Rep FlagF";
    begin
        S.Reset();
        if Before <> '' then
            S.Act(Before);
        if Handed then
            V.SetTableView(Row);
        if After <> '' then
            S.Act(After);
        V.Run();
        exit(S.Result());
    end;

    local procedure PortSort(Before: Text; Handed: Boolean; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 R7 Port Sort";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        if Before <> '' then
            S.Act(Before);
        if Handed then
            V.SetTableView(Row);
        if After <> '' then
            S.Act(After);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure PortOth(Before: Text; Handed: Boolean; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 R7 Port Oth";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        if Before <> '' then
            S.Act(Before);
        if Handed then
            V.SetTableView(Row);
        if After <> '' then
            S.Act(After);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure PortFlagF(Before: Text; Handed: Boolean; After: Text): Text
    var
        S: Codeunit "REC FG1 R7 Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 R7 Port FlagF";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        if Before <> '' then
            S.Act(Before);
        if Handed then
            V.SetTableView(Row);
        if After <> '' then
            S.Act(After);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result());
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; CellName: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(CellName, Got);
        Observer.Expect(CellName, Want);
    end;
}
