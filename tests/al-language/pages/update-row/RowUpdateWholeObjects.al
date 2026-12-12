// Objects of the RowUpdateWhole* probes in this folder: own table 91003 (the choice of the case) and the editable Lists 91010 (no row triggers) and 91011 (OnAfterGetRecord, OnAfterGetCurrRecord, OnModifyRecord) over the table 91001 of RowUpdateObjects.al.
// Facts, rules and BC versions: see the header of RowUpdateWholePlain.al.
// local object: the page's own row, filter and key behavior is under test (probe writer 10563)
table 91003 "PGU Cfg2"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Mode; Integer) { }
        field(3; Upd; Integer) { }
        field(4; Other; Integer) { }
        field(5; RecAfter; Text[50]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 91010 "PGU Whole Plain"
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
                    Cfg: Record "PGU Cfg2";
                    Other: Record "PGU Row";
                begin
                    Cfg.Get(1);
                    Other.Get(Cfg.Other);
                    case Cfg.Mode of
                        1:
                            Rec.Id := Cfg.Other;
                        2:
                            Rec := Other;
                        3:
                            begin
                                Other.Name := 'changed';
                                Rec := Other;
                            end;
                        4:
                            begin
                                Rec.Id := Cfg.Other;
                                Rec.Name := 'edited';
                            end;
                        5:
                            Rec.Name := 'edited';
                        6:
                            begin
                                Rec.Id := Other.Id;
                                Rec.Grp := Other.Grp;
                                Rec.Name := Other.Name;
                            end;
                        7:
                            Rec.TransferFields(Other, true);
                    end;
                    case Cfg.Upd of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.Id) + '/' + Rec.Name, 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }
}

page 91011 "PGU Whole Trig"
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
                    Cfg: Record "PGU Cfg2";
                    Other: Record "PGU Row";
                begin
                    Cfg.Get(1);
                    Other.Get(Cfg.Other);
                    case Cfg.Mode of
                        1:
                            Rec.Id := Cfg.Other;
                        2:
                            Rec := Other;
                        3:
                            begin
                                Other.Name := 'changed';
                                Rec := Other;
                            end;
                        4:
                            begin
                                Rec.Id := Cfg.Other;
                                Rec.Name := 'edited';
                            end;
                        5:
                            Rec.Name := 'edited';
                        6:
                            begin
                                Rec.Id := Other.Id;
                                Rec.Grp := Other.Grp;
                                Rec.Name := Other.Name;
                            end;
                        7:
                            Rec.TransferFields(Other, true);
                    end;
                    case Cfg.Upd of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Cfg.Get(1);
                    Cfg.RecAfter := CopyStr(Format(Rec.Id) + '/' + Rec.Name, 1, 50);
                    Cfg.Modify();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PGU Whole Log";
    begin
        Log.Add('g' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PGU Whole Log";
    begin
        Log.Add('c' + Format(Rec.Id) + '/x' + Format(xRec.Id));
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PGU Whole Log";
    begin
        Log.Add('m' + Format(Rec.Id) + '/' + Rec.Name);
        exit(true);
    end;
}
