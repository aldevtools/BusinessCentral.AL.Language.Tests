// Support objects of the "XTF" ports.
table 61603 "XTF Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[10]) { }
        field(3; Other; Integer) { }
        field(4; Parent; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Other) { }
    }
}

table 61604 "XTF Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[10]) { }
        field(3; Other; Integer) { }
        field(4; Parent; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Other) { }
    }
}

codeunit 61936 "XTF State"
{
    SingleInstance = true;

    var
        Port: Text;
        Action: Text;
        Place: Text;
        Turn: Text;
        Log: Text;
        Data: Text;
        Records: Integer;
        LineRecords: Integer;
        Calls: Integer;
        Filtered: Boolean;

    // Turn: 1, 2 = that record, E = every record, S = the first action of "A+B" at record 1 and the second one at record 2.
    procedure RunCell(NewPort: Text; NewAction: Text; NewPlace: Text; NewTurn: Text; WithView: Boolean): Text
    var
        Row: Record "XTF Row";
        Line: Record "XTF Line";
        Ids: Text;
    begin
        Port := NewPort;
        Action := NewAction;
        Place := NewPlace;
        Turn := NewTurn;
        Filtered := WithView;
        Log := '';
        Data := '';
        Records := 0;
        LineRecords := 0;
        Calls := 0;
        Line.DeleteAll();
        Row.DeleteAll();
        AddRow(10, 'A', 3);
        AddRow(20, 'B', 1);
        AddRow(30, 'C', 2);
        if Port.StartsWith('Two') or Port.StartsWith('Nested') then begin
            AddLine(110, 'a', 3, 10);
            AddLine(120, 'b', 1, 10);
            AddLine(210, 'c', 2, 20);
            AddLine(310, 'd', 3, 30);
            AddLine(320, 'e', 1, 30);
        end;
        Commit();
        if not Codeunit.Run(Codeunit::"XTF Run") then
            Data := 'ERR ' + CopyStr(GetLastErrorText(), 1, 120);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Ids += Format(Row.Id) + ' ';
            until Row.Next() = 0;
        exit(Place + Turn + '=' + Data + '~' + Log + '~' + Ids.TrimEnd() + ';;');
    end;

    local procedure AddRow(Id: Integer; Name: Text; Other: Integer)
    var
        Row: Record "XTF Row";
    begin
        Row.Id := Id;
        Row.Name := CopyStr(Name, 1, 10);
        Row.Other := Other;
        Row.Insert();
    end;

    local procedure AddLine(Id: Integer; Name: Text; Other: Integer; Parent: Integer)
    var
        Line: Record "XTF Line";
    begin
        Line.Id := Id;
        Line.Name := CopyStr(Name, 1, 10);
        Line.Other := Other;
        Line.Parent := Parent;
        Line.Insert();
    end;

    procedure PortName(): Text
    begin
        exit(Port);
    end;

    procedure WithView(): Boolean
    begin
        exit(Filtered);
    end;

    procedure SetData(D: Text)
    begin
        Data := D;
    end;

    procedure Get(var R: Record "XTF Row"; Here: Text): Boolean
    begin
        Records += 1;
        Log += 'a' + Format(R.Id, 0, 9) + ' ';
        if Records + LineRecords > 12 then
            exit(true);
        Act(Here, R);
    end;

    procedure Field(var R: Record "XTF Row"; Here: Text): Boolean
    begin
        Calls += 1;
        if Calls > 60 then
            exit(true);
        Act(Here, R);
    end;

    procedure Post(var R: Record "XTF Row")
    begin
        Log += 'o' + Format(R.Id, 0, 9);
    end;

    local procedure Act(Here: Text; var R: Record "XTF Row")
    begin
        if Here <> Place then
            exit;
        case Turn of
            'S':
                if Records <= 2 then
                    Write(Action.Split('+').Get(Records), R);
            'E', Format(Records):
                Write(Action, R);
        end;
    end;

    local procedure Write(What: Text; var R: Record "XTF Row")
    var
        Other: Record "XTF Row";
    begin
        case What of
            'HIGH':
                R.Id := R.Id + 1000;
            'ZERO':
                R.Id := 0;
            'TO10':
                R.Id := 10;
            'TO30':
                R.Id := 30;
            'RENHIGH':
                R.Rename(R.Id + 1000);
            'RENMID':
                R.Rename(25);
            'RESET':
                R.Reset();
            'KEY':
                R.SetCurrentKey(Other);
            'DESC':
                R.SetAscending(Id, false);
            'KEYDESC':
                begin
                    R.SetCurrentKey(Other);
                    R.SetAscending(Other, false);
                end;
            'FOWN':
                R.SetRange(Id, R.Id);
            'F30':
                R.SetRange(Id, 30);
            'FNOT':
                R.SetFilter(Id, '<>20');
            'FALL':
                R.SetFilter(Id, '<>999');
            'MARK':
                begin
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
            'NEXT':
                if R.Next() = 0 then;
            'COMPANY':
                R.ChangeCompany(CompanyName());
            'DELOWN':
                R.Delete();
            'DEL20':
                begin
                    Other.Get(20);
                    Other.Delete();
                end;
            'INS15':
                AddRow(15, 'M', 4);
        end;
    end;

    procedure Get(var R: Record "XTF Line"; Here: Text): Boolean
    begin
        LineRecords += 1;
        Log += 'l' + Format(R.Id, 0, 9) + ' ';
        if Records + LineRecords > 12 then
            exit(true);
        Act(Here, R);
    end;

    procedure Field(var R: Record "XTF Line"; Here: Text): Boolean
    begin
        Calls += 1;
        if Calls > 60 then
            exit(true);
        Act(Here, R);
    end;

    local procedure Act(Here: Text; var R: Record "XTF Line")
    begin
        if Here <> Place then
            exit;
        if Turn = Format(LineRecords) then
            Write(Action, R);
    end;

    local procedure Write(What: Text; var R: Record "XTF Line")
    begin
        case What of
            'HIGH':
                R.Id := R.Id + 1000;
            'ZERO':
                R.Id := 0;
            'TO10':
                R.Id := 110;
            'TO30':
                R.Id := 320;
            'RENHIGH':
                R.Rename(R.Id + 1000);
            'RENMID':
                R.Rename(115);
            'RESET':
                R.Reset();
            'KEY':
                R.SetCurrentKey(Other);
            'DESC':
                R.SetAscending(Id, false);
            'KEYDESC':
                begin
                    R.SetCurrentKey(Other);
                    R.SetAscending(Other, false);
                end;
            'FOWN':
                R.SetRange(Id, R.Id);
            'F30':
                R.SetRange(Id, 320);
            'FNOT':
                R.SetFilter(Id, '<>120');
            'FALL':
                R.SetFilter(Id, '<>999');
            'MARK':
                begin
                    R.Mark(true);
                    R.MarkedOnly(true);
                end;
            'NEXT':
                if R.Next() = 0 then;
            'COMPANY':
                R.ChangeCompany(CompanyName());
            'DELOWN':
                R.Delete();
        end;
    end;
}

codeunit 61937 "XTF Run"
{
    trigger OnRun()
    var
        S: Codeunit "XTF State";
        H: Record "XTF Row";
        TempBlob: Codeunit "Temp Blob";
        OneV: XmlPort "XTF Variable One";
        OneF: XmlPort "XTF Fixed One";
        OnceV: XmlPort "XTF Variable Once";
        OnceF: XmlPort "XTF Fixed Once";
        TwoV: XmlPort "XTF Variable Two";
        TwoF: XmlPort "XTF Fixed Two";
        NestedV: XmlPort "XTF Variable Nested";
        NestedF: XmlPort "XTF Fixed Nested";
        OutS: OutStream;
        InS: InStream;
        Data: Text;
    begin
        H.SetRange(Id, 10, 20);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        case S.PortName() of
            'One V':
                begin
                    if S.WithView() then
                        OneV.SetTableView(H);
                    OneV.SetDestination(OutS);
                    OneV.Export();
                end;
            'One F':
                begin
                    if S.WithView() then
                        OneF.SetTableView(H);
                    OneF.SetDestination(OutS);
                    OneF.Export();
                end;
            'Once V':
                begin
                    if S.WithView() then
                        OnceV.SetTableView(H);
                    OnceV.SetDestination(OutS);
                    OnceV.Export();
                end;
            'Once F':
                begin
                    if S.WithView() then
                        OnceF.SetTableView(H);
                    OnceF.SetDestination(OutS);
                    OnceF.Export();
                end;
            'Two V':
                begin
                    if S.WithView() then
                        TwoV.SetTableView(H);
                    TwoV.SetDestination(OutS);
                    TwoV.Export();
                end;
            'Two F':
                begin
                    if S.WithView() then
                        TwoF.SetTableView(H);
                    TwoF.SetDestination(OutS);
                    TwoF.Export();
                end;
            'Nested V':
                begin
                    if S.WithView() then
                        NestedV.SetTableView(H);
                    NestedV.SetDestination(OutS);
                    NestedV.Export();
                end;
            'Nested F':
                begin
                    if S.WithView() then
                        NestedF.SetTableView(H);
                    NestedF.SetDestination(OutS);
                    NestedF.Export();
                end;
        end;
        if TempBlob.HasValue() then begin
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
            InS.Read(Data);
        end;
        S.SetData(Data);
    end;
}
