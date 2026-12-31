// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-data-type
// Scope: in-scope (Cloud-compatible)
// Pages and page extensions that declare procedures named like CurrPage methods. Every own procedure logs 'own'.
// Fixtures of codeunit 54741 "OPM Own Method Tests".

table 58420 "OPM Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; PK; Integer) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 54740 "OPM Log"
{
    SingleInstance = true;

    var
        Logged: Text;
        Cell: Integer;

    procedure Add(Value: Text)
    begin
        Logged += Value;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Logged;
        Logged := '';
        exit(Result);
    end;

    procedure SetCell(Value: Integer)
    begin
        Cell := Value;
    end;

    procedure GetCell(): Integer
    begin
        exit(Cell);
    end;
}

page 58422 "OPM Own Local"
{
    PageType = Card;
    SourceTable = "OPM Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "OPM Row";
                    Id: Text;
                begin
                    case Log.GetCell() of
                        1:
                            CurrPage.SaveRecord();
                        2:
                            CurrPage.Update();
                        3:
                            CurrPage.Update(false);
                        4:
                            CurrPage.SetSelectionFilter(Row);
                        5:
                            Id := CurrPage.ObjectId();
                        6:
                            CurrPage.Run();
                        7:
                            CurrPage.RunModal();
                        8:
                            CurrPage.Close();
                        9:
                            CurrPage.SetTableView(Row);
                        10:
                            CurrPage.SetRecord(Row);
                        11:
                            CurrPage.GetRecord(Row);
                        12:
                            SaveRecord();
                        13:
                            Update();
                        14:
                            Update(false);
                        15:
                            Close();
                        16:
                            SetSelectionFilter(Row);
                        17:
                            Id := ObjectId();
                        18:
                            Run();
                        19:
                            RunModal();
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure SaveRecord()
    begin
        Log.Add('own');
    end;

    local procedure Update()
    begin
        Log.Add('own');
    end;

    local procedure Close()
    begin
        Log.Add('own');
    end;

    local procedure SetSelectionFilter(var Row: Record "OPM Row")
    begin
        Log.Add('own');
    end;

    local procedure ObjectId(): Text
    begin
        Log.Add('own');
    end;

    local procedure SetTableView(var Row: Record "OPM Row")
    begin
        Log.Add('own');
    end;

    local procedure SetRecord(var Row: Record "OPM Row")
    begin
        Log.Add('own');
    end;

    local procedure GetRecord(var Row: Record "OPM Row")
    begin
        Log.Add('own');
    end;

    local procedure Run()
    begin
        Log.Add('own');
    end;

    local procedure RunModal()
    begin
        Log.Add('own');
    end;
}

page 58423 "OPM Own Access"
{
    PageType = CardPart;
    SourceTable = "OPM Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "OPM Row";
                begin
                    case Log.GetCell() of
                        1:
                            CurrPage.SaveRecord();
                        2:
                            CurrPage.Update();
                        3:
                            CurrPage.SetSelectionFilter(Row);
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    procedure SaveRecord()
    begin
        Log.Add('own');
    end;

    internal procedure Update()
    begin
        Log.Add('own');
    end;

    protected procedure SetSelectionFilter(var Row: Record "OPM Row")
    begin
        Log.Add('own');
    end;
}

page 58424 "OPM Own List"
{
    PageType = List;
    SourceTable = "OPM Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(PK; Rec.PK) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Id: Text;
                begin
                    case Log.GetCell() of
                        1:
                            CurrPage.SaveRecord;
                        2:
                            CurrPage.Update;
                        3:
                            Id := CurrPage.ObjectId;
                        4:
                            CurrPage.Close;
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure SaveRecord()
    begin
        Log.Add('own');
    end;

    local procedure Update()
    begin
        Log.Add('own');
    end;

    local procedure ObjectId(): Text
    begin
        Log.Add('own');
    end;

    local procedure Close()
    begin
        Log.Add('own');
    end;
}

page 58425 "OPM Own Other Signature"
{
    PageType = Card;
    SourceTable = "OPM Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Go)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    case Log.GetCell() of
                        1:
                            CurrPage.Update(false);
                        2:
                            Update(false);
                        3:
                            CurrPage.SaveRecord();
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure Update(Number: Integer)
    begin
        Log.Add('own');
    end;

    local procedure SaveRecord(Number: Integer)
    begin
        Log.Add('own');
    end;
}

page 58426 "OPM Own In Extension"
{
    PageType = Card;
    SourceTable = "OPM Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }
}

pageextension 58426 "OPM Own In Extension Ext" extends "OPM Own In Extension"
{
    actions
    {
        addlast(Processing)
        {
            action(GoExt)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "OPM Row";
                    Id: Text;
                begin
                    case Log.GetCell() of
                        1:
                            CurrPage.SaveRecord();
                        2:
                            CurrPage.Update();
                        3:
                            CurrPage.Update(false);
                        4:
                            CurrPage.Close();
                        5:
                            CurrPage.SetSelectionFilter(Row);
                        6:
                            Id := CurrPage.ObjectId();
                        7:
                            CurrPage.Run();
                        8:
                            SaveRecord();
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure SaveRecord()
    begin
        Log.Add('own');
    end;

    local procedure Update()
    begin
        Log.Add('own');
    end;

    local procedure Close()
    begin
        Log.Add('own');
    end;

    local procedure SetSelectionFilter(var Row: Record "OPM Row")
    begin
        Log.Add('own');
    end;

    local procedure ObjectId(): Text
    begin
        Log.Add('own');
    end;

    local procedure Run()
    begin
        Log.Add('own');
    end;
}

page 58427 "OPM Protected In Base"
{
    PageType = Card;
    SourceTable = "OPM Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
        }
    }

    var
        Log: Codeunit "OPM Log";

    protected procedure SaveRecord()
    begin
        Log.Add('base');
    end;

    protected procedure Update()
    begin
        Log.Add('base');
    end;

    protected procedure Close()
    begin
        Log.Add('base');
    end;
}

pageextension 58427 "OPM Protected In Base Ext" extends "OPM Protected In Base"
{
    actions
    {
        addlast(Processing)
        {
            action(GoExt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    case Log.GetCell() of
                        1:
                            CurrPage.SaveRecord();
                        2:
                            CurrPage.Update();
                        3:
                            CurrPage.Close();
                        4:
                            SaveRecord();
                    end;
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";
}
