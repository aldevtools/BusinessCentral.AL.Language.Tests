// Objects of G1ReadersUnderSet.al. A filter in filter group 1 stays on the table for the session, so they are used by nothing else.

enum 84620 "G1R Kind"
{
    Extensible = false;
    value(0; " ") { }
    value(1; A) { }
    value(2; B) { }
    value(3; C) { }
}

table 84621 "G1R Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Kind; Enum "G1R Kind") { }
        field(10; "Row Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("G1R Row");
        }
        field(11; "Id Sum"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("G1R Row".Id);
        }
    }
    keys { key(PK; Code) { } }
}

table 84622 "G1R Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Kind; Enum "G1R Kind") { }
        field(4; "Parent Code"; Code[10]) { }
        field(11; "Lookup Kind"; Enum "G1R Kind")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1R Parent".Kind where(Code = field("Parent Code")));
        }
    }
    keys { key(PK; Id) { } }
}

page 84620 "G1R Card"
{
    PageType = Card;
    SourceTable = "G1R Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }
}

page 84628 "G1R List"
{
    PageType = List;
    SourceTable = "G1R Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

report 84620 "G1R Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "G1R Row")
        {
            trigger OnAfterGetRecord()
            begin
                Acc += Format(Row.Id);
            end;
        }
    }

    var
        Acc: Text;

    procedure Seen(): Text
    begin
        exit(Acc);
    end;
}

query 84620 "G1R Query"
{
    elements
    {
        dataitem(Row; "G1R Row")
        {
            column(Id; Id) { }
        }
    }
}

codeunit 84628 "G1R Reader"
{
    // rows a fresh database variable sees
    procedure DbRows() T: Text
    var
        X: Record "G1R Row";
    begin
        if X.FindSet() then
            repeat
                T += Format(X.Id);
            until X.Next() = 0;
    end;

    // rows a fresh temporary variable holding rows 1..6 sees
    procedure TempRows() T: Text
    var
        X: Record "G1R Row" temporary;
    begin
        Fill(X);
        if X.FindSet() then
            repeat
                T += Format(X.Id);
            until X.Next() = 0;
    end;

    procedure Fill(var X: Record "G1R Row" temporary)
    var
        I: Integer;
    begin
        for I := 1 to 6 do begin
            X.Init();
            X.Id := I;
            X.Tag := I;
            case I of
                1, 3, 5:
                    X.Kind := Enum::"G1R Kind"::A;
                4:
                    X.Kind := Enum::"G1R Kind"::C;
                else
                    X.Kind := Enum::"G1R Kind"::B;
            end;
            X."Parent Code" := CopyStr(SelectStr(I, 'PB,PA,PC,PA,PA,PB'), 1, MaxStrLen(X."Parent Code"));
            X.Insert();
        end;
    end;

    procedure G1(): Text
    var
        X: Record "G1R Row";
    begin
        X.FilterGroup(1);
        exit(X.GetFilters());
    end;

    procedure SetAdd()
    var
        X: Record "G1R Row";
    begin
        X.FilterGroup(1);
        X.SetRange(Tag, 3, 5);
        X.FilterGroup(0);
    end;
}

codeunit 84621 "G1R Task"
{
    trigger OnRun()
    var
        Reader: Codeunit "G1R Reader";
        Parameters: Dictionary of [Text, Text];
        Result: Dictionary of [Text, Text];
    begin
        Parameters := Page.GetBackgroundParameters();
        if Parameters.Get('mode') = 'Inside' then
            Reader.SetAdd();
        Result.Add('r', StrSubstNo('db %1 tmp %2 g1 %3', Reader.DbRows(), Reader.TempRows(), Reader.G1()));
        Page.SetBackgroundTaskResult(Result);
    end;
}

codeunit 84622 "G1R Fail"
{
    trigger OnRun()
    var
        Reader: Codeunit "G1R Reader";
    begin
        Reader.SetAdd();
        Error('boom');
    end;
}

// Go runs one call and returns the set kind followed by the parts it saw, each starting with '|'. The call runs inside an
// asserterror, and the set is taken back afterwards.
codeunit 84623 "G1R Cell"
{
    var
        Holder: Record "G1R Row";
        Reader: Codeunit "G1R Reader";
        Out: TextBuilder;
        Kind: Text;

    procedure Go(Call: Text; SetKind: Text): Text
    begin
        Kind := SetKind;
        Clear(Out);
        Setup();
        ClearLastError();
        asserterror Body(Call);
        if GetLastErrorText() <> 'OK' then
            Out.Append(StrSubstNo('|ERR %1', GetLastErrorText()));
        TakeBack();
        exit(Kind + Out.ToText());
    end;

    procedure Note(T: Text)
    begin
        Out.Append(T);
    end;

    local procedure TakeBack()
    var
        X: Record "G1R Row";
    begin
        X.FilterGroup(1);
        if X.GetFilter(Id) <> '' then
            X.SetRange(Id);
        if X.GetFilter(Tag) <> '' then
            X.SetRange(Tag);
        if X.GetFilter(Kind) <> '' then
            X.SetRange(Kind);
        if X.GetFilter("Lookup Kind") <> '' then
            X.SetRange("Lookup Kind");
        X.FilterGroup(0);
    end;

    local procedure Setup()
    var
        Row: Record "G1R Row";
        TempRow: Record "G1R Row" temporary;
    begin
        TakeBack();
        Row.DeleteAll();
        Reader.Fill(TempRow);
        TempRow.FindSet();
        repeat
            Row := TempRow;
            Row.Insert();
        until TempRow.Next() = 0;
        AddParent('PA', Enum::"G1R Kind"::A);
        AddParent('PB', Enum::"G1R Kind"::B);
        AddParent('PC', Enum::"G1R Kind"::C);
        Commit();
    end;

    local procedure AddParent(ParentCode: Code[10]; ParentKind: Enum "G1R Kind")
    var
        Parent: Record "G1R Parent";
    begin
        if Parent.Get(ParentCode) then
            Parent.Delete();
        Parent.Code := ParentCode;
        Parent.Kind := ParentKind;
        Parent.Insert();
    end;

    // the set of the given kind, made by the global Holder variable
    local procedure SetIt()
    begin
        Holder.FilterGroup(1);
        if Kind = 'S' then
            Holder.SetFilter(Kind, '<>%1&<>%2', Enum::"G1R Kind"::B, Enum::"G1R Kind"::C)
        else
            Holder.SetFilter("Lookup Kind", '<>%1&<>%2', Enum::"G1R Kind"::B, Enum::"G1R Kind"::C);
        Holder.FilterGroup(0);
    end;

    local procedure Body(Call: Text)
    begin
        case CopyStr(Call, 1, 1) of
            'A':
                TempSetter(Call);
            'B':
                Readers(Call);
            'C':
                BackgroundTask(Call);
            'D':
                Keeps(Call);
        end;
        TakeBack();
        Error('OK');
    end;

    local procedure See(Label: Text)
    begin
        Out.Append(StrSubstNo('|%1 db %2 tmp %3 g1 %4', Label, Reader.DbRows(), Reader.TempRows(), Reader.G1()));
    end;

    local procedure TempSetter(Call: Text)
    var
        TempRow: Record "G1R Row" temporary;
        Other: Record "G1R Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Self: Text;
        I: Integer;
    begin
        Reader.Fill(TempRow);
        if not Call.EndsWith('NoSet') then
            SetIt();
        See('pre');
        TempRow.FilterGroup(1);
        case Call.Replace('NoSet', '') of
            'A_SetView':
                TempRow.SetView('where(Tag=filter(3..5))');
            'A_SetRecFilter':
                begin
                    TempRow.Get(5);
                    TempRow.SetRecFilter();
                end;
            'A_CopyFilter':
                begin
                    Other.SetRange(Id, 3, 5);
                    Other.CopyFilter(Id, TempRow.Tag);
                end;
            'A_SetRangeSecond':
                TempRow.SetRange(Tag, 3, 5);
            'A_RefSetView':
                begin
                    RecRef.Open(Database::"G1R Row", true);
                    for I := 1 to 6 do begin
                        RecRef.Init();
                        FldRef := RecRef.Field(1);
                        FldRef.Value := I;
                        FldRef := RecRef.Field(2);
                        FldRef.Value := I;
                        FldRef := RecRef.Field(3);
                        if (I = 1) or (I = 3) or (I = 5) then
                            FldRef.Value := 1
                        else
                            FldRef.Value := 2;
                        FldRef := RecRef.Field(4);
                        FldRef.Value := SelectStr(I, 'PB,PA,PC,PA,PA,PB');
                        RecRef.Insert();
                    end;
                    RecRef.FilterGroup(1);
                    RecRef.SetView('where(Tag=filter(3..5))');
                    RecRef.FilterGroup(0);
                end;
        end;
        TempRow.FilterGroup(0);
        See('post');
        if Call.StartsWith('A_RefSetView') then begin
            if RecRef.FindSet() then
                repeat
                    FldRef := RecRef.Field(1);
                    Self += Format(FldRef.Value);
                until RecRef.Next() = 0;
        end else
            if TempRow.FindSet() then
                repeat
                    Self += Format(TempRow.Id);
                until TempRow.Next() = 0;
        Out.Append('|self ' + Self);
    end;

    local procedure Readers(Call: Text)
    var
        Parent: Record "G1R Parent";
        Card: TestPage "G1R Card";
        List: TestPage "G1R List";
        Rep: Report "G1R Report";
        Qry: Query "G1R Query";
        Parts: List of [Text];
        T: Text;
    begin
        Parts := Call.Split('_');
        SetIt();
        Holder.FilterGroup(1);
        case Parts.Get(3) of
            'SetView':
                Holder.SetView('where(Tag=filter(3..5))');
            'SetRange':
                Holder.SetRange(Tag, 3, 5);
        end;
        Holder.FilterGroup(0);
        case Parts.Get(2) of
            'CardView', 'CardEdit':
                begin
                    if Parts.Get(2) = 'CardView' then
                        Card.OpenView()
                    else
                        Card.OpenEdit();
                    if Card.First() then
                        repeat
                            T += Card.Id.Value();
                        until not Card.Next();
                    Out.Append('|p ' + T);
                    Card.Close();
                end;
            'ListView', 'ListEdit':
                begin
                    if Parts.Get(2) = 'ListView' then
                        List.OpenView()
                    else
                        List.OpenEdit();
                    if List.First() then
                        repeat
                            T += List.Id.Value();
                        until not List.Next();
                    Out.Append('|p ' + T);
                    List.Close();
                end;
            'RunCard':
                Page.Run(Page::"G1R Card");
            'RunList':
                Page.Run(Page::"G1R List");
            'Report':
                begin
                    Rep.RunModal();
                    Out.Append('|r ' + Rep.Seen());
                end;
            'Query':
                begin
                    Qry.Open();
                    while Qry.Read() do
                        T += Format(Qry.Id);
                    Qry.Close();
                    Out.Append('|q ' + T);
                end;
            'FlowCount':
                begin
                    Parent.Get('PA');
                    Parent.CalcFields("Row Count", "Id Sum");
                    Out.Append(StrSubstNo('|f count %1 sum %2', Parent."Row Count", Parent."Id Sum"));
                end;
            'Codeunit':
                Out.Append('|c ' + Reader.DbRows());
        end;
        See('after');
    end;

    local procedure BackgroundTask(Call: Text)
    var
        Card: TestPage "G1R Card";
        Parameters: Dictionary of [Text, Text];
        Result: Dictionary of [Text, Text];
        Mode: Text;
    begin
        Mode := Call.Split('_').Get(3);
        if Mode = 'Set' then
            SetIt();
        See('pre');
        Card.OpenView();
        Parameters.Add('mode', Mode);
        Result := Card.RunPageBackgroundTask(Codeunit::"G1R Task", Parameters, false);
        Out.Append('|child ' + Result.Get('r'));
        Card.Close();
        See('parent');
    end;

    [TryFunction]
    local procedure TrySet()
    begin
        Reader.SetAdd();
        Error('boom');
    end;

    local procedure Keeps(Call: Text)
    var
        OtherRow: Record "G1R Row";
        Company: Record Company;
        T: Text;
    begin
        case Call of
            'D_Commit':
                begin
                    SetIt();
                    See('pre');
                    Commit();
                    See('post');
                end;
            'D_ErrorAfter':
                begin
                    SetIt();
                    asserterror Error('boom');
                    See('post');
                end;
            'D_SetInAssertError':
                begin
                    SetIt();
                    asserterror begin
                        Reader.SetAdd();
                        Error('boom');
                    end;
                    See('post');
                end;
            'D_SetInRunFail':
                begin
                    SetIt();
                    Commit();
                    if not Codeunit.Run(Codeunit::"G1R Fail") then
                        Out.Append('|failed');
                    See('post');
                end;
            'D_SetInTry':
                begin
                    SetIt();
                    if not TrySet() then
                        Out.Append('|failed');
                    See('post');
                end;
            'D_TakeBackInAssertError':
                begin
                    SetIt();
                    asserterror begin
                        TakeBack();
                        Error('boom');
                    end;
                    See('post');
                end;
            'D_Company', 'D_CompanyHolder':
                begin
                    Company.SetFilter(Name, '<>%1', CompanyName());
                    if not Company.FindFirst() then begin
                        Out.Append('|one company');
                        exit;
                    end;
                    OtherRow.ChangeCompany(Company.Name);
                    OtherRow.DeleteAll();
                    FillOtherCompany(OtherRow);
                    if Call = 'D_CompanyHolder' then
                        Holder.ChangeCompany(Company.Name);
                    SetIt();
                    if OtherRow.FindSet() then
                        repeat
                            T += Format(OtherRow.Id);
                        until OtherRow.Next() = 0;
                    Out.Append('|other ' + T);
                    See('own');
                    OtherRow.FilterGroup(1);
                    Out.Append('|otherg1 ' + OtherRow.GetFilters());
                    OtherRow.FilterGroup(0);
                    if Call = 'D_CompanyHolder' then
                        Holder.ChangeCompany(CompanyName());
                    TakeBack();
                    OtherRow.DeleteAll();
                end;
        end;
    end;

    local procedure FillOtherCompany(var OtherRow: Record "G1R Row")
    var
        TempRow: Record "G1R Row" temporary;
        Parent: Record "G1R Parent";
        OtherParent: Record "G1R Parent";
    begin
        Reader.Fill(TempRow);
        TempRow.FindSet();
        repeat
            OtherRow.TransferFields(TempRow);
            OtherRow.Insert();
        until TempRow.Next() = 0;
        OtherParent.ChangeCompany(OtherRow.CurrentCompany());
        OtherParent.DeleteAll();
        if Parent.FindSet() then
            repeat
                OtherParent.TransferFields(Parent);
                OtherParent.Insert();
            until Parent.Next() = 0;
    end;
}
