// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: own objects (EFK ...)
// Probe: from al-runner issues 8230 and 6924 (an outside reporter's suite). Neighbors of EnumBlankCaptionNeighbors.al.
// Area: TestPage.Filter.SetFilter on an Enum field of Lists and Worksheets, over a temporary table and a database table, opened with
//   OpenEdit and OpenView, then what GetFilter reads and which rows First()/Next() show.
// Replace_*: a filter text after another one on the same field (K: an Enum with captions, P: an Enum without captions).
// NeList_*, NeSecond_*: a list with a "<>" part before or after a caption.
// Landing_*: a temporary Worksheet with its own OnFindRecord (F) and OnNextRecord (N): the row after SetFilter on the primary key,
//   a Text field and an Enum field, from row 3 (row 4 after an earlier filter), the trigger calls, and the row of the Next() after it.
// Pages: LD List, TL List over a temporary table, DW Worksheet, TW Worksheet over a temporary table, FW as TW with the two triggers.
// Each expected text holds one "##" entry per page instance; [..] is GetFilter after each SetFilter, rows = the ids shown (0 = the new line).
// local object: the captions, triggers and page kinds are what the test checks.
enum 87260 "EFK Kind"
{
    value(0; " ") { Caption = ' '; }
    value(1; Open) { Caption = 'Open'; }
    value(2; Released) { Caption = 'Released'; }
    value(3; Pending) { Caption = 'Pending Approval'; }
}
enum 87261 "EFK Plain"
{
    value(0; " ") { }
    value(1; Open) { }
    value(2; Released) { }
    value(3; Pending) { }
}
table 87260 "EFK Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; K; Enum "EFK Kind") { }
        field(4; P; Enum "EFK Plain") { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    procedure Fill()
    var
        I: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for I := 1 to 6 do begin
            Rec.Init();
            Rec.Id := I;
            Rec.Name := 'R' + Format(I);
            Rec.K := "EFK Kind".FromInteger((I - 1) mod 4);
            Rec.P := "EFK Plain".FromInteger((I - 1) mod 4);
            Rec.Insert();
        end;
    end;
}
codeunit 87260 "EFK Log"
{
    SingleInstance = true;
    var
        Entries: Text;
    procedure Add(T: Text)
    begin
        Entries += T + ';';
    end;
    procedure Take() R: Text
    begin
        R := Entries;
        Entries := '';
    end;
}
page 87260 "EFK LD"
{
    PageType = List;
    SourceTable = "EFK Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(KCtl; Rec.K) { ApplicationArea = All; }
                field(PCtl; Rec.P) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
}
page 87265 "EFK TL"
{
    PageType = List;
    SourceTable = "EFK Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(KCtl; Rec.K) { ApplicationArea = All; }
                field(PCtl; Rec.P) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
}
page 87266 "EFK DW"
{
    PageType = Worksheet;
    SourceTable = "EFK Line";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(KCtl; Rec.K) { ApplicationArea = All; }
                field(PCtl; Rec.P) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
}
page 87267 "EFK TW"
{
    PageType = Worksheet;
    SourceTable = "EFK Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(KCtl; Rec.K) { ApplicationArea = All; }
                field(PCtl; Rec.P) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
}
page 87268 "EFK FW"
{
    PageType = Worksheet;
    SourceTable = "EFK Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(KCtl; Rec.K) { ApplicationArea = All; }
                field(PCtl; Rec.P) { ApplicationArea = All; }
            }
        }
    }
    actions { area(Processing) { action(FillRows) { ApplicationArea = All; trigger OnAction() begin Rec.Fill(); if Rec.FindFirst() then; CurrPage.Update(false); end; } } }
    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "EFK Log";
    begin
        Log.Add('F' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer) Moved: Integer
    var
        Log: Codeunit "EFK Log";
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '>' + Format(Moved));
    end;
}
codeunit 87261 "EFK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "EFK Log";

    [TryFunction]
    local procedure Set_LD(var P: TestPage "EFK LD"; F: Text; T: Text)
    begin
        case F of
            'Id': P.Filter.SetFilter(Id, T);
            'Name': P.Filter.SetFilter(Name, T);
            'K': P.Filter.SetFilter(K, T);
            'P': P.Filter.SetFilter(P, T);
        end;
    end;

    local procedure Get_LD(var P: TestPage "EFK LD"; F: Text): Text
    begin
        case F of
            'Id': exit('[' + P.Filter.GetFilter(Id) + ']');
            'Name': exit('[' + P.Filter.GetFilter(Name) + ']');
            'K': exit('[' + P.Filter.GetFilter(K) + ']');
            'P': exit('[' + P.Filter.GetFilter(P) + ']');
        end;
    end;

    local procedure Step_LD(var P: TestPage "EFK LD"; F: Text; T: Text): Text
    begin
        if Set_LD(P, F, T) then
            exit(Get_LD(P, F));
        exit('error ' + GetLastErrorText());
    end;

    local procedure Rows_LD(var P: TestPage "EFK LD") R: Text
    var
        N: Integer;
    begin
        if P.First() then
            repeat
                R += P.IdCtl.Value();
                N += 1;
            until (N > 10) or not P.Next();
    end;

    local procedure Open_LD(var P: TestPage "EFK LD"; View: Boolean)
    var
        Line: Record "EFK Line";
    begin
        Clear(P);
        Line.DeleteAll();
        if View then
            P.OpenView()
        else
            P.OpenEdit();
        P.FillRows.Invoke();
        if P.First() then;
        Log.Take();
    end;

    [TryFunction]
    local procedure Set_TL(var P: TestPage "EFK TL"; F: Text; T: Text)
    begin
        case F of
            'Id': P.Filter.SetFilter(Id, T);
            'Name': P.Filter.SetFilter(Name, T);
            'K': P.Filter.SetFilter(K, T);
            'P': P.Filter.SetFilter(P, T);
        end;
    end;

    local procedure Get_TL(var P: TestPage "EFK TL"; F: Text): Text
    begin
        case F of
            'Id': exit('[' + P.Filter.GetFilter(Id) + ']');
            'Name': exit('[' + P.Filter.GetFilter(Name) + ']');
            'K': exit('[' + P.Filter.GetFilter(K) + ']');
            'P': exit('[' + P.Filter.GetFilter(P) + ']');
        end;
    end;

    local procedure Step_TL(var P: TestPage "EFK TL"; F: Text; T: Text): Text
    begin
        if Set_TL(P, F, T) then
            exit(Get_TL(P, F));
        exit('error ' + GetLastErrorText());
    end;

    local procedure Rows_TL(var P: TestPage "EFK TL") R: Text
    var
        N: Integer;
    begin
        if P.First() then
            repeat
                R += P.IdCtl.Value();
                N += 1;
            until (N > 10) or not P.Next();
    end;

    local procedure Open_TL(var P: TestPage "EFK TL"; View: Boolean)
    var
        Line: Record "EFK Line";
    begin
        Clear(P);
        Line.DeleteAll();
        if View then
            P.OpenView()
        else
            P.OpenEdit();
        P.FillRows.Invoke();
        if P.First() then;
        Log.Take();
    end;

    [TryFunction]
    local procedure Set_DW(var P: TestPage "EFK DW"; F: Text; T: Text)
    begin
        case F of
            'Id': P.Filter.SetFilter(Id, T);
            'Name': P.Filter.SetFilter(Name, T);
            'K': P.Filter.SetFilter(K, T);
            'P': P.Filter.SetFilter(P, T);
        end;
    end;

    local procedure Get_DW(var P: TestPage "EFK DW"; F: Text): Text
    begin
        case F of
            'Id': exit('[' + P.Filter.GetFilter(Id) + ']');
            'Name': exit('[' + P.Filter.GetFilter(Name) + ']');
            'K': exit('[' + P.Filter.GetFilter(K) + ']');
            'P': exit('[' + P.Filter.GetFilter(P) + ']');
        end;
    end;

    local procedure Step_DW(var P: TestPage "EFK DW"; F: Text; T: Text): Text
    begin
        if Set_DW(P, F, T) then
            exit(Get_DW(P, F));
        exit('error ' + GetLastErrorText());
    end;

    local procedure Rows_DW(var P: TestPage "EFK DW") R: Text
    var
        N: Integer;
    begin
        if P.First() then
            repeat
                R += P.IdCtl.Value();
                N += 1;
            until (N > 10) or not P.Next();
    end;

    local procedure Open_DW(var P: TestPage "EFK DW"; View: Boolean)
    var
        Line: Record "EFK Line";
    begin
        Clear(P);
        Line.DeleteAll();
        if View then
            P.OpenView()
        else
            P.OpenEdit();
        P.FillRows.Invoke();
        if P.First() then;
        Log.Take();
    end;

    [TryFunction]
    local procedure Set_TW(var P: TestPage "EFK TW"; F: Text; T: Text)
    begin
        case F of
            'Id': P.Filter.SetFilter(Id, T);
            'Name': P.Filter.SetFilter(Name, T);
            'K': P.Filter.SetFilter(K, T);
            'P': P.Filter.SetFilter(P, T);
        end;
    end;

    local procedure Get_TW(var P: TestPage "EFK TW"; F: Text): Text
    begin
        case F of
            'Id': exit('[' + P.Filter.GetFilter(Id) + ']');
            'Name': exit('[' + P.Filter.GetFilter(Name) + ']');
            'K': exit('[' + P.Filter.GetFilter(K) + ']');
            'P': exit('[' + P.Filter.GetFilter(P) + ']');
        end;
    end;

    local procedure Step_TW(var P: TestPage "EFK TW"; F: Text; T: Text): Text
    begin
        if Set_TW(P, F, T) then
            exit(Get_TW(P, F));
        exit('error ' + GetLastErrorText());
    end;

    local procedure Rows_TW(var P: TestPage "EFK TW") R: Text
    var
        N: Integer;
    begin
        if P.First() then
            repeat
                R += P.IdCtl.Value();
                N += 1;
            until (N > 10) or not P.Next();
    end;

    local procedure Open_TW(var P: TestPage "EFK TW"; View: Boolean)
    var
        Line: Record "EFK Line";
    begin
        Clear(P);
        Line.DeleteAll();
        if View then
            P.OpenView()
        else
            P.OpenEdit();
        P.FillRows.Invoke();
        if P.First() then;
        Log.Take();
    end;

    [TryFunction]
    local procedure Set_FW(var P: TestPage "EFK FW"; F: Text; T: Text)
    begin
        case F of
            'Id': P.Filter.SetFilter(Id, T);
            'Name': P.Filter.SetFilter(Name, T);
            'K': P.Filter.SetFilter(K, T);
            'P': P.Filter.SetFilter(P, T);
        end;
    end;

    local procedure Get_FW(var P: TestPage "EFK FW"; F: Text): Text
    begin
        case F of
            'Id': exit('[' + P.Filter.GetFilter(Id) + ']');
            'Name': exit('[' + P.Filter.GetFilter(Name) + ']');
            'K': exit('[' + P.Filter.GetFilter(K) + ']');
            'P': exit('[' + P.Filter.GetFilter(P) + ']');
        end;
    end;

    local procedure Step_FW(var P: TestPage "EFK FW"; F: Text; T: Text): Text
    begin
        if Set_FW(P, F, T) then
            exit(Get_FW(P, F));
        exit('error ' + GetLastErrorText());
    end;

    local procedure Rows_FW(var P: TestPage "EFK FW") R: Text
    var
        N: Integer;
    begin
        if P.First() then
            repeat
                R += P.IdCtl.Value();
                N += 1;
            until (N > 10) or not P.Next();
    end;

    local procedure Open_FW(var P: TestPage "EFK FW"; View: Boolean)
    var
        Line: Record "EFK Line";
    begin
        Clear(P);
        Line.DeleteAll();
        if View then
            P.OpenView()
        else
            P.OpenEdit();
        P.FillRows.Invoke();
        if P.First() then;
        Log.Take();
    end;

    // Stands on row 3, or with an earlier filter on row 4 of it, sets the filter: GetFilter, the row, the page's own trigger calls, the next row.
    local procedure Land(View: Boolean; F: Text; Earlier: Text; T: Text) R: Text
    var
        P: TestPage "EFK FW";
    begin
        Open_FW(P, View);
        P.GoToKey(3);
        if Earlier <> '' then begin
            if Set_FW(P, F, Earlier) then;
            P.GoToKey(4);
        end;
        Log.Take();
        R := ' ## ' + F + ' ' + Earlier + ' > ' + T + ': ' + Step_FW(P, F, T) + ' at ' + P.IdCtl.Value() + ' ' + Log.Take();
        if P.Next() then
            R += ' next ' + P.IdCtl.Value();
        P.Close();
    end;

    [Test]
    procedure Replace_DW_K_Edit()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' =Open ' + Step_DW(P, 'K', '=Open');
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>'''' ' + Step_DW(P, 'K', '<>''''');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' =Open ' + Step_DW(P, 'K', '=Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        R += ' =Open ' + Step_DW(P, 'K', '=Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Released ' + Step_DW(P, 'K', 'Released');
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Released|Open ' + Step_DW(P, 'K', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open [<>1] Open [1]' +
            ' ## K =Open [] <>Open [<>1] Open [1]' +
            ' ## K <>'''' [<>0] Open [1]' +
            ' ## K <>Open [<>1] =Open [<>1]' +
            ' ## K Open [Open] =Open [Open]' +
            ' ## K <>Open [<>1] Released [2]' +
            ' ## K <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_DW_K_View()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' =Open ' + Step_DW(P, 'K', '=Open');
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>'''' ' + Step_DW(P, 'K', '<>''''');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' =Open ' + Step_DW(P, 'K', '=Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        R += ' =Open ' + Step_DW(P, 'K', '=Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Released ' + Step_DW(P, 'K', 'Released');
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' Released|Open ' + Step_DW(P, 'K', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open [<>1] Open [1]' +
            ' ## K =Open [] <>Open [<>1] Open [1]' +
            ' ## K <>'''' [<>0] Open [1]' +
            ' ## K <>Open [<>1] =Open [<>1]' +
            ' ## K Open [Open] =Open [Open]' +
            ' ## K <>Open [<>1] Released [2]' +
            ' ## K <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_TL_K_Edit()
    var
        P: TestPage "EFK TL";
        R: Text;
    begin
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' =Open ' + Step_TL(P, 'K', '=Open');
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>'''' ' + Step_TL(P, 'K', '<>''''');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' =Open ' + Step_TL(P, 'K', '=Open');
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        R += ' =Open ' + Step_TL(P, 'K', '=Open');
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Released ' + Step_TL(P, 'K', 'Released');
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Released|Open ' + Step_TL(P, 'K', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open [<>1] Open [1]' +
            ' ## K =Open [] <>Open [<>1] Open [1]' +
            ' ## K <>'''' [<>0] Open [1]' +
            ' ## K <>Open [<>1] =Open [<>1]' +
            ' ## K Open [Open] =Open [Open]' +
            ' ## K <>Open [<>1] Released [2]' +
            ' ## K <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_TL_K_View()
    var
        P: TestPage "EFK TL";
        R: Text;
    begin
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' =Open ' + Step_TL(P, 'K', '=Open');
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>'''' ' + Step_TL(P, 'K', '<>''''');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' =Open ' + Step_TL(P, 'K', '=Open');
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        R += ' =Open ' + Step_TL(P, 'K', '=Open');
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Released ' + Step_TL(P, 'K', 'Released');
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' Released|Open ' + Step_TL(P, 'K', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open [<>1] Open [1]' +
            ' ## K =Open [] <>Open [<>1] Open [1]' +
            ' ## K <>'''' [<>0] Open [1]' +
            ' ## K <>Open [<>1] =Open [<>1]' +
            ' ## K Open [Open] =Open [Open]' +
            ' ## K <>Open [<>1] Released [2]' +
            ' ## K <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_TW_K_View()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' Open ' + Step_TW(P, 'K', 'Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' =Open ' + Step_TW(P, 'K', '=Open');
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' Open ' + Step_TW(P, 'K', 'Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>'''' ' + Step_TW(P, 'K', '<>''''');
        R += ' Open ' + Step_TW(P, 'K', 'Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' =Open ' + Step_TW(P, 'K', '=Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' Open ' + Step_TW(P, 'K', 'Open');
        R += ' =Open ' + Step_TW(P, 'K', '=Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' Released ' + Step_TW(P, 'K', 'Released');
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' Released|Open ' + Step_TW(P, 'K', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open [<>1] Open [1]' +
            ' ## K =Open [] <>Open [<>1] Open [1]' +
            ' ## K <>'''' [<>0] Open [1]' +
            ' ## K <>Open [<>1] =Open [<>1]' +
            ' ## K Open [Open] =Open [Open]' +
            ' ## K <>Open [<>1] Released [2]' +
            ' ## K <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_DW_P_Edit()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' =Open ' + Step_DW(P, 'P', '=Open');
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>'''' ' + Step_DW(P, 'P', '<>''''');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' =Open ' + Step_DW(P, 'P', '=Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        R += ' =Open ' + Step_DW(P, 'P', '=Open');
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Released ' + Step_DW(P, 'P', 'Released');
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Released|Open ' + Step_DW(P, 'P', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## P <>Open [<>1] Open [1]' +
            ' ## P =Open [] <>Open [<>1] Open [1]' +
            ' ## P <>'''' [<>0] Open [1]' +
            ' ## P <>Open [<>1] =Open [<>1]' +
            ' ## P Open [Open] =Open [Open]' +
            ' ## P <>Open [<>1] Released [2]' +
            ' ## P <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_DW_P_View()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' =Open ' + Step_DW(P, 'P', '=Open');
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>'''' ' + Step_DW(P, 'P', '<>''''');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' =Open ' + Step_DW(P, 'P', '=Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        R += ' =Open ' + Step_DW(P, 'P', '=Open');
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Released ' + Step_DW(P, 'P', 'Released');
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' Released|Open ' + Step_DW(P, 'P', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## P <>Open [<>1] Open [1]' +
            ' ## P =Open [] <>Open [<>1] Open [1]' +
            ' ## P <>'''' [<>0] Open [1]' +
            ' ## P <>Open [<>1] =Open [<>1]' +
            ' ## P Open [Open] =Open [Open]' +
            ' ## P <>Open [<>1] Released [2]' +
            ' ## P <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_TW_P_Edit()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' =Open ' + Step_TW(P, 'P', '=Open');
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>'''' ' + Step_TW(P, 'P', '<>''''');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' =Open ' + Step_TW(P, 'P', '=Open');
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        R += ' =Open ' + Step_TW(P, 'P', '=Open');
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Released ' + Step_TW(P, 'P', 'Released');
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Released|Open ' + Step_TW(P, 'P', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## P <>Open [<>1] Open [1]' +
            ' ## P =Open [] <>Open [<>1] Open [1]' +
            ' ## P <>'''' [<>0] Open [1]' +
            ' ## P <>Open [<>1] =Open [<>1]' +
            ' ## P Open [Open] =Open [Open]' +
            ' ## P <>Open [<>1] Released [2]' +
            ' ## P <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure Replace_TW_P_View()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' =Open ' + Step_TW(P, 'P', '=Open');
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>'''' ' + Step_TW(P, 'P', '<>''''');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' =Open ' + Step_TW(P, 'P', '=Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        R += ' =Open ' + Step_TW(P, 'P', '=Open');
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Released ' + Step_TW(P, 'P', 'Released');
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' Released|Open ' + Step_TW(P, 'P', 'Released|Open');
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## P <>Open [<>1] Open [1]' +
            ' ## P =Open [] <>Open [<>1] Open [1]' +
            ' ## P <>'''' [<>0] Open [1]' +
            ' ## P <>Open [<>1] =Open [<>1]' +
            ' ## P Open [Open] =Open [Open]' +
            ' ## P <>Open [<>1] Released [2]' +
            ' ## P <>Open [<>1] Released|Open [Released|Open]', R, 'BC reading');
    end;

    [Test]
    procedure NeList_LD_Edit()
    var
        P: TestPage "EFK LD";
        R: Text;
    begin
        Open_LD(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_LD(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_LD(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_LD(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_LD(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_LD(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_LD(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_LD(P, 'K', 'Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_LD(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_LD(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_LD(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_LD(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_LD(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_LD(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_LD(P, 'P', 'Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## K <>Open|=Released [<>1|2] rows 13450' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 260' +
            ' ## P <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## P <>Open|=Released [<>1|2] rows 13450' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 260', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_LD_Edit()
    var
        P: TestPage "EFK LD";
        R: Text;
    begin
        Open_LD(P, false);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_LD(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, false);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_LD(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 30' +
            ' ## P Released|<>Open [Released] rows 30', R, 'BC reading');
    end;

    [Test]
    procedure NeList_LD_View()
    var
        P: TestPage "EFK LD";
        R: Text;
    begin
        Open_LD(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_LD(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_LD(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_LD(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_LD(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_LD(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_LD(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_LD(P, 'K', 'Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_LD(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_LD(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_LD(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_LD(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_LD(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_LD(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_LD(P, 'P', 'Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 1345' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 123456' +
            ' ## K <>Open|=Released [<>1|2] rows 1345' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 1345' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 26' +
            ' ## P <>Open|Released [<>1|2] rows 1345' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 123456' +
            ' ## P <>Open|=Released [<>1|2] rows 1345' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 1345' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 26', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_LD_View()
    var
        P: TestPage "EFK LD";
        R: Text;
    begin
        Open_LD(P, true);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_LD(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        Open_LD(P, true);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_LD(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_LD(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 3' +
            ' ## P Released|<>Open [Released] rows 3', R, 'BC reading');
    end;

    [Test]
    procedure NeList_TL_Edit()
    var
        P: TestPage "EFK TL";
        R: Text;
    begin
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TL(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_TL(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_TL(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_TL(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TL(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TL(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_TL(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_TL(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_TL(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_TL(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TL(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_TL(P, 'P', 'Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## K <>Open|=Released [<>1|2] rows 13450' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 260' +
            ' ## P <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## P <>Open|=Released [<>1|2] rows 13450' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 260', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_TL_Edit()
    var
        P: TestPage "EFK TL";
        R: Text;
    begin
        Open_TL(P, false);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_TL(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, false);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_TL(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 30' +
            ' ## P Released|<>Open [Released] rows 30', R, 'BC reading');
    end;

    [Test]
    procedure NeList_TL_View()
    var
        P: TestPage "EFK TL";
        R: Text;
    begin
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TL(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_TL(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_TL(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TL(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_TL(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TL(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_TL(P, 'K', 'Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TL(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_TL(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_TL(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_TL(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_TL(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TL(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_TL(P, 'P', 'Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 1345' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 123456' +
            ' ## K <>Open|=Released [<>1|2] rows 1345' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 1345' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 26' +
            ' ## P <>Open|Released [<>1|2] rows 1345' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 123456' +
            ' ## P <>Open|=Released [<>1|2] rows 1345' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 1345' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 26', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_TL_View()
    var
        P: TestPage "EFK TL";
        R: Text;
    begin
        Open_TL(P, true);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_TL(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        Open_TL(P, true);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_TL(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_TL(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 3' +
            ' ## P Released|<>Open [Released] rows 3', R, 'BC reading');
    end;

    [Test]
    procedure NeList_DW_Edit()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_DW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_DW(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_DW(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_DW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_DW(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_DW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_DW(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_DW(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_DW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_DW(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## K <>Open|=Released [<>1|2] rows 13450' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 260' +
            ' ## P <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## P <>Open|=Released [<>1|2] rows 13450' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 260', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_DW_Edit()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, false);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_DW(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, false);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_DW(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 30' +
            ' ## P Released|<>Open [Released] rows 30', R, 'BC reading');
    end;

    [Test]
    procedure NeList_DW_View()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_DW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_DW(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_DW(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_DW(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_DW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_DW(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_DW(P, 'K', 'Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_DW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_DW(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_DW(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_DW(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_DW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_DW(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_DW(P, 'P', 'Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## K <>Open|=Released [<>1|2] rows 13450' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 260' +
            ' ## P <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## P <>Open|=Released [<>1|2] rows 13450' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 260', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_DW_View()
    var
        P: TestPage "EFK DW";
        R: Text;
    begin
        Open_DW(P, true);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_DW(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        Open_DW(P, true);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_DW(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_DW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 30' +
            ' ## P Released|<>Open [Released] rows 30', R, 'BC reading');
    end;

    [Test]
    procedure NeList_TW_Edit()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_TW(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_TW(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## K';
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_TW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TW(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_TW(P, 'K', 'Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_TW(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_TW(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_TW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TW(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## K <>Open|=Released [<>1|2] rows 13450' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 260' +
            ' ## P <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## P <>Open|=Released [<>1|2] rows 13450' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 260', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_TW_Edit()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, false);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_TW(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, false);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_TW(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 30' +
            ' ## P Released|<>Open [Released] rows 30', R, 'BC reading');
    end;

    [Test]
    procedure NeList_TW_View()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open|<>Released ' + Step_TW(P, 'K', '<>Open|<>Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open|=Released ' + Step_TW(P, 'K', '<>Open|=Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open ' + Step_TW(P, 'K', '<>Open');
        R += ' <>Open|Released ' + Step_TW(P, 'K', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## K';
        R += ' <>Open|Released ' + Step_TW(P, 'K', '<>Open|Released');
        R += ' Open ' + Step_TW(P, 'K', 'Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open|<>Released ' + Step_TW(P, 'P', '<>Open|<>Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open|=Released ' + Step_TW(P, 'P', '<>Open|=Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open ' + Step_TW(P, 'P', '<>Open');
        R += ' <>Open|Released ' + Step_TW(P, 'P', '<>Open|Released');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' <>Open|Released ' + Step_TW(P, 'P', '<>Open|Released');
        R += ' Open ' + Step_TW(P, 'P', 'Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## K <>Open|=Released [<>1|2] rows 13450' +
            ' ## K <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## K <>Open|Released [<>1|2] Open [1] rows 260' +
            ' ## P <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|<>Released [<>1|<>2] rows 1234560' +
            ' ## P <>Open|=Released [<>1|2] rows 13450' +
            ' ## P <>Open [<>1] <>Open|Released [<>1|2] rows 13450' +
            ' ## P <>Open|Released [<>1|2] Open [1] rows 260', R, 'BC reading');
    end;

    [Test]
    procedure NeSecond_TW_View()
    var
        P: TestPage "EFK TW";
        R: Text;
    begin
        Open_TW(P, true);
        R += ' ## K';
        R += ' Released|<>Open ' + Step_TW(P, 'K', 'Released|<>Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        Open_TW(P, true);
        R += ' ## P';
        R += ' Released|<>Open ' + Step_TW(P, 'P', 'Released|<>Open');
        R += ' rows ' + Rows_TW(P);
        P.Close();
        R := R.Trim();
        Assert.AreEqual(
            '## K Released|<>Open [Released] rows 30' +
            ' ## P Released|<>Open [Released] rows 30', R, 'BC reading');
    end;

    [Test]
    procedure Landing_Name_Edit()
    var
        R: Text;
    begin
        R += Land(false, 'Name', '', 'R3');
        R += Land(false, 'Name', '', 'R5');
        R += Land(false, 'Name', '', 'R2..R5');
        R += Land(false, 'Name', '', 'R*');
        R += Land(false, 'Name', '', '');
        R += Land(false, 'Name', 'R2..R5', '');
        R += Land(false, 'Name', 'R2..R5', 'R3..R6');
        R := R.Trim();
        Assert.AreEqual(
            '## Name  > R3: [R3] at 3 F-;N1>0; next 0' +
            ' ## Name  > R5: [R5] at 5 F-;N1>0; next 0' +
            ' ## Name  > R2..R5: [R2..R5] at 2 F-;N1>1;N1>1;N1>1;N1>0; next 3' +
            ' ## Name  > R*: [R*] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Name  > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Name R2..R5 > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Name R2..R5 > R3..R6: [R3..R6] at 3 F-;N1>1;N1>1;N1>1;N1>0; next 4', R, 'BC reading');
    end;

    [Test]
    procedure Landing_Name_View()
    var
        R: Text;
    begin
        R += Land(true, 'Name', '', 'R3');
        R += Land(true, 'Name', '', 'R5');
        R += Land(true, 'Name', '', 'R2..R5');
        R += Land(true, 'Name', '', 'R*');
        R += Land(true, 'Name', '', '');
        R += Land(true, 'Name', 'R2..R5', '');
        R += Land(true, 'Name', 'R2..R5', 'R3..R6');
        R := R.Trim();
        Assert.AreEqual(
            '## Name  > R3: [R3] at 3 F-;N1>0; next 0' +
            ' ## Name  > R5: [R5] at 5 F-;N1>0; next 0' +
            ' ## Name  > R2..R5: [R2..R5] at 2 F-;N1>1;N1>1;N1>1;N1>0; next 3' +
            ' ## Name  > R*: [R*] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Name  > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Name R2..R5 > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Name R2..R5 > R3..R6: [R3..R6] at 3 F-;N1>1;N1>1;N1>1;N1>0; next 4', R, 'BC reading');
    end;

    [Test]
    procedure Landing_Id_Edit()
    var
        R: Text;
    begin
        R += Land(false, 'Id', '', '3');
        R += Land(false, 'Id', '', '5');
        R += Land(false, 'Id', '', '1..3');
        R += Land(false, 'Id', '', '2..5');
        R += Land(false, 'Id', '', '');
        R += Land(false, 'Id', '2..5', '');
        R += Land(false, 'Id', '2..5', '3..6');
        R := R.Trim();
        Assert.AreEqual(
            '## Id  > 3: [3] at 3 F-;N1>0; next 3' +
            ' ## Id  > 5: [5] at 5 F-;N1>0; next 5' +
            ' ## Id  > 1..3: [1..3] at 1 F-;N1>1;N1>1;N1>0; next 2' +
            ' ## Id  > 2..5: [2..5] at 2 F-;N1>1;N1>1;N1>1;N1>0; next 3' +
            ' ## Id  > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Id 2..5 > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Id 2..5 > 3..6: [3..6] at 3 F-;N1>1;N1>1;N1>1;N1>0; next 4', R, 'BC reading');
    end;

    [Test]
    procedure Landing_Id_View()
    var
        R: Text;
    begin
        R += Land(true, 'Id', '', '3');
        R += Land(true, 'Id', '', '5');
        R += Land(true, 'Id', '', '1..3');
        R += Land(true, 'Id', '', '2..5');
        R += Land(true, 'Id', '', '');
        R += Land(true, 'Id', '2..5', '');
        R += Land(true, 'Id', '2..5', '3..6');
        R := R.Trim();
        Assert.AreEqual(
            '## Id  > 3: [3] at 3 F-;N1>0; next 3' +
            ' ## Id  > 5: [5] at 5 F-;N1>0; next 5' +
            ' ## Id  > 1..3: [1..3] at 1 F-;N1>1;N1>1;N1>0; next 2' +
            ' ## Id  > 2..5: [2..5] at 2 F-;N1>1;N1>1;N1>1;N1>0; next 3' +
            ' ## Id  > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Id 2..5 > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## Id 2..5 > 3..6: [3..6] at 3 F-;N1>1;N1>1;N1>1;N1>0; next 4', R, 'BC reading');
    end;

    [Test]
    procedure Landing_K_Edit()
    var
        R: Text;
    begin
        R += Land(false, 'K', '', 'Released');
        R += Land(false, 'K', '', '<>Open');
        R += Land(false, 'K', '', '');
        R += Land(false, 'K', '<>Open', '');
        R := R.Trim();
        Assert.AreEqual(
            '## K  > Released: [Released] at 3 F-;N1>0; next 0' +
            ' ## K  > <>Open: [<>1] at 1 F-;N1>1;N1>1;N1>1;N1>0; next 3' +
            ' ## K  > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## K <>Open > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2', R, 'BC reading');
    end;

    [Test]
    procedure Landing_K_View()
    var
        R: Text;
    begin
        R += Land(true, 'K', '', 'Released');
        R += Land(true, 'K', '', '<>Open');
        R += Land(true, 'K', '', '');
        R += Land(true, 'K', '<>Open', '');
        R := R.Trim();
        Assert.AreEqual(
            '## K  > Released: [Released] at 3 F-;N1>0; next 0' +
            ' ## K  > <>Open: [<>1] at 1 F-;N1>1;N1>1;N1>1;N1>0; next 3' +
            ' ## K  > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2' +
            ' ## K <>Open > : [] at 1 F-;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0; next 2', R, 'BC reading');
    end;
}
