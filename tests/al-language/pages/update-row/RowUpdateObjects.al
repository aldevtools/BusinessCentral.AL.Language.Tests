// Objects of the RowUpdate* probes in this folder: own tables 91001 (rows) and 91002 (the choice of the case) and pages 91003 to 91007 (Field table and own table; NavigatePage and List; one editable List).
// Facts, rules and BC versions: see the header of RowUpdateRowNavOpen.al.
// local object: the page's own row, filter and key behavior is under test (probe writer 10563)
table 91001 "PGU Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Grp; Integer) { }
        field(3; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 91002 "PGU Cfg"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; FilterOp; Integer) { }
        field(3; KeyOp; Integer) { }
        field(4; Upd; Boolean) { }
        field(5; Cur; Integer) { }
        field(6; Other; Integer) { }
        field(7; RecAfter; Text[50]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 91003 "PGU Field Nav"
{
    PageType = NavigatePage;
    SourceTable = Field;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(FieldName; Rec.FieldName) { ApplicationArea = All; }
                field(No; Rec."No.") { ApplicationArea = All; }
                field(TableNo; Rec.TableNo) { ApplicationArea = All; }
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
                InFooterBar = true;

                trigger OnAction()
                var
                    Cfg: Record "PGU Cfg";
                begin
                    Cfg.Get(1);
                    case Cfg.FilterOp of
                        1:
                            Rec.SetRange(TableNo, Database::"PGU Row");
                        2:
                            begin
                                Rec.SetRange(TableNo, Database::"PGU Row");
                                Rec.SetFilter("No.", '<>%1', Cfg.Cur);
                            end;
                        3:
                            begin
                                Rec.SetRange(TableNo, Database::"PGU Row");
                                Rec.SetFilter("No.", '<>%1', Cfg.Other);
                            end;
                        4:
                            Rec.SetRange(TableNo, 0);
                    end;
                    case Cfg.KeyOp of
                        1:
                            begin
                                Rec.TableNo := Database::"PGU Row";
                                Rec."No." := Cfg.Other;
                            end;
                        2:
                            begin
                                Rec.TableNo := Database::"PGU Row";
                                Rec."No." := 99;
                            end;
                        3:
                            begin
                                Rec.TableNo := Database::"PGU Row";
                                Rec."No." := Cfg.Cur;
                            end;
                        4:
                            begin
                                Rec.TableNo := 0;
                                Rec."No." := 0;
                            end;
                    end;
                    CurrPage.Update(Cfg.Upd);
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.TableNo = Database::"PGU Row") + '/' + Format(Rec."No."), 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(TableNo, Database::"PGU Row");
    end;

}

page 91004 "PGU Row Nav"
{
    PageType = NavigatePage;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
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
                InFooterBar = true;

                trigger OnAction()
                var
                    Cfg: Record "PGU Cfg";
                begin
                    Cfg.Get(1);
                    case Cfg.FilterOp of
                        1:
                            Rec.SetRange(Grp, 1);
                        2:
                            begin
                                Rec.SetRange(Grp, 1);
                                Rec.SetFilter(Id, '<>%1', Cfg.Cur);
                            end;
                        3:
                            begin
                                Rec.SetRange(Grp, 1);
                                Rec.SetFilter(Id, '<>%1', Cfg.Other);
                            end;
                        4:
                            Rec.SetRange(Grp, 99);
                    end;
                    case Cfg.KeyOp of
                        1:
                            Rec.Id := Cfg.Other;
                        2:
                            Rec.Id := 99;
                        3:
                            Rec.Id := Cfg.Cur;
                        4:
                            Rec.Id := 0;
                    end;
                    CurrPage.Update(Cfg.Upd);
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.Id), 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

}

page 91005 "PGU Field List"
{
    PageType = List;
    SourceTable = Field;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(FieldName; Rec.FieldName) { ApplicationArea = All; }
                field(No; Rec."No.") { ApplicationArea = All; }
                field(TableNo; Rec.TableNo) { ApplicationArea = All; }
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
                InFooterBar = true;

                trigger OnAction()
                var
                    Cfg: Record "PGU Cfg";
                begin
                    Cfg.Get(1);
                    case Cfg.FilterOp of
                        1:
                            Rec.SetRange(TableNo, Database::"PGU Row");
                        2:
                            begin
                                Rec.SetRange(TableNo, Database::"PGU Row");
                                Rec.SetFilter("No.", '<>%1', Cfg.Cur);
                            end;
                        3:
                            begin
                                Rec.SetRange(TableNo, Database::"PGU Row");
                                Rec.SetFilter("No.", '<>%1', Cfg.Other);
                            end;
                        4:
                            Rec.SetRange(TableNo, 0);
                    end;
                    case Cfg.KeyOp of
                        1:
                            begin
                                Rec.TableNo := Database::"PGU Row";
                                Rec."No." := Cfg.Other;
                            end;
                        2:
                            begin
                                Rec.TableNo := Database::"PGU Row";
                                Rec."No." := 99;
                            end;
                        3:
                            begin
                                Rec.TableNo := Database::"PGU Row";
                                Rec."No." := Cfg.Cur;
                            end;
                        4:
                            begin
                                Rec.TableNo := 0;
                                Rec."No." := 0;
                            end;
                    end;
                    CurrPage.Update(Cfg.Upd);
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.TableNo = Database::"PGU Row") + '/' + Format(Rec."No."), 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(TableNo, Database::"PGU Row");
    end;

}

page 91006 "PGU Row List"
{
    PageType = List;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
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
                InFooterBar = true;

                trigger OnAction()
                var
                    Cfg: Record "PGU Cfg";
                begin
                    Cfg.Get(1);
                    case Cfg.FilterOp of
                        1:
                            Rec.SetRange(Grp, 1);
                        2:
                            begin
                                Rec.SetRange(Grp, 1);
                                Rec.SetFilter(Id, '<>%1', Cfg.Cur);
                            end;
                        3:
                            begin
                                Rec.SetRange(Grp, 1);
                                Rec.SetFilter(Id, '<>%1', Cfg.Other);
                            end;
                        4:
                            Rec.SetRange(Grp, 99);
                    end;
                    case Cfg.KeyOp of
                        1:
                            Rec.Id := Cfg.Other;
                        2:
                            Rec.Id := 99;
                        3:
                            Rec.Id := Cfg.Cur;
                        4:
                            Rec.Id := 0;
                    end;
                    CurrPage.Update(Cfg.Upd);
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.Id), 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

}

page 91007 "PGU Row Edit"
{
    PageType = List;
    SourceTable = "PGU Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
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
                InFooterBar = true;

                trigger OnAction()
                var
                    Cfg: Record "PGU Cfg";
                begin
                    Cfg.Get(1);
                    case Cfg.FilterOp of
                        1:
                            Rec.SetRange(Grp, 1);
                        2:
                            begin
                                Rec.SetRange(Grp, 1);
                                Rec.SetFilter(Id, '<>%1', Cfg.Cur);
                            end;
                        3:
                            begin
                                Rec.SetRange(Grp, 1);
                                Rec.SetFilter(Id, '<>%1', Cfg.Other);
                            end;
                        4:
                            Rec.SetRange(Grp, 99);
                    end;
                    case Cfg.KeyOp of
                        1:
                            Rec.Id := Cfg.Other;
                        2:
                            Rec.Id := 99;
                        3:
                            Rec.Id := Cfg.Cur;
                        4:
                            Rec.Id := 0;
                    end;
                    CurrPage.Update(Cfg.Upd);
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.Id), 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange(Grp, 1);
    end;

}
