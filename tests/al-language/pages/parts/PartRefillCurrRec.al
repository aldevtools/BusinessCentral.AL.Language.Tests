// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
// Scope: in-scope
// local object: the host's row triggers, its field's OnValidate and the part's own refill are what is under test, and no shared
//   fixture has a temporary source table keyed on Item No. and Line No. with three Boolean link fields
// Fixtures used: shared Assert (60021); own tables 91141-91142, pages 91143-91150 and 91153-91164, codeunit 91151, test codeunit 91152
// Probe (al-runner issue 10255): a Card refills its ListPart over a temporary table (Reset, SetRange on the link field,
//   DeleteAll, Insert, SetRange on three Boolean fields, the part's CurrPage.Update(false)) from OnAfterGetRecord when its row
//   changes and from a host field's OnValidate. The part links on the host's "No." and two Boolean constants. The card opens on
//   I1 of a view of I1 and I2 (Page.Run after SetTableView and SetRecord, behind TestPage.Trap). Cells: with an empty
//   OnAfterGetCurrRecord on the host, after the field refilled the part on I1, GoToRecord(I2) and the part's First; the same
//   without the refill on I1 and on the card without OnAfterGetCurrRecord; then one fact varied per cell: the part's GoToKey on
//   either row and Last, a host Previous back to I1, GoToRecord(I2) again, the field again on I2, a host Next or GoToKey instead
//   of GoToRecord, a read of the part before the move, the OpenEdit route, the part's filter text, a host field whose OnValidate
//   is empty, a part refill without CurrPage.Update(false), a refill from a host action, a third row and back to the first, a
//   refill that clears its link-field filter, the part over a stored table, a card with one more field, a refill that ends
//   with CurrPage.Update(true), the field set twice, the part's value read or its Last before the move, the part's Next after
//   it, Previous after the field refilled the part on I2, and two logging cards, with and without OnAfterGetCurrRecord (host
//   triggers and the part's filter groups 4 and 0 at each refill). Results are the part's "Item No." or `no row`.
// Follow-up probe (al-runner issue 10260), on the logging cards, one fact varied per cell against their cells: the field set
//   twice on I1 (each card), GoToRecord(I2) without a refill on I1 and then the field on I2 (each card), the card with
//   OnAfterGetCurrRecord opened by OpenEdit; a part control typed into before the field's first refill (Line No. set to 20000
//   and to its own value 10000, and the link field Item No. set to the host row key I1), then the field set twice (each card)
//   or the field and GoToRecord(I2); GoToRecord(I2) again after the refill and the move; and the field set twice on each
//   logging card over a part whose refill runs no CurrPage.Update(false) (pages 91162-91164). Results are the logs.
// Fact (observed on BC 27.5, 28.5 and 29.0): a part's CurrPage.Update(false) or Update(true) from the host field's OnValidate
//   keeps the part's filters outside the link as its view; after a move of a host that declares OnAfterGetCurrRecord, the part's
//   filters outside the link are that view again, under the new row's link. The part's First after the field refilled it on I1
//   and GoToRecord(I2):
//     card with OnAfterGetCurrRecord                     no row  (also after Next, GoToKey, OpenEdit, a part read or Last
//                                                                before the move, the field set twice, an action refill, a
//                                                                refill with Update(true), a stored part, one more host
//                                                                field, GoToRecord(I2) again and a third row; the part's Last
//                                                                also no row, its Next and its GoToKey on I1 and on I2
//                                                                false, its Filter.GetFilter("Item No.") I2)
//     the field refilled the part on I2, then Previous   no row
//     the same without the refill on I1                  I2
//     card without OnAfterGetCurrRecord                  I2
//     a refill without CurrPage.Update(false)            I2
//     a refill that clears its link-field filter         I2
//     a host field whose OnValidate is empty             I2
//     host Previous back to I1, a third row then I1      I1
//     the field again on I2                              I2
//   The logging cards show the same at the open: after OnAfterGetCurrRecord the part holds the view it opened with (no filter).
//   Without OnAfterGetCurrRecord the part keeps the last refill's filters.
// Fact (follow-up, the same on BC 27.5, 28.5 and 29.0): after the field's OnValidate refilled the part, its next refill reads
//   the link in group 4 again without a host move (the second refill on I1 reads g4=I1); a refill without
//   CurrPage.Update(false) reads it too, so the host's refresh after the OnValidate sets it, not the part's Update; and without
//   that Update the refill's own group-0 filter is gone after the open and after the OnValidate (g0= on both cards), where with
//   it the card without OnAfterGetCurrRecord keeps it (g0=I1). Without a refill on I1, GoToRecord(I2) of the card with
//   OnAfterGetCurrRecord drops the group-0 filter of the move's refill again (the view it opened with: the field's refill on I2
//   reads g0=), where the card without it keeps g0=I2; its open by OpenEdit drops it as the trapped Run does. A value typed
//   into either part control before the field's first refill (Line No. set to 20000 or to its own 10000, the link field
//   Item No. set to the host row key I1) changes none of these logs. GoToRecord(I2) again reruns AGR(I1) with a refill, then
//   AGR(I1), AGCR(I1) and AGR(I2) with a refill and AGCR(I2), and the part shows no row.
// Not measured: a non-temporary part on the logging cards, a refill from a host action or from the part's own code on them, a
//   Validate of the field from code instead of the page field, a part filtered by the test or whose action ran, the link field
//   set to another key before the first refill, a host field other than the one that refills, the OpenEdit route for the field
//   set twice or for a move, and host moves other than GoToRecord on the logging cards. Refills under other shapes:
//   PartRefillTestFilter.al and PartRefillShapes.al.
// Fact (GoToRecord to a row and GoToRecord to it again, after the field refilled the part on N01, the first row; both return
//   true). Asserted from the observe run of this pull request on BC 27.5 and 28.5, which agree; its 29.0 leg lost its runner, so
//   the run of these assertions is the first measurement on 29.0.
//   When the row is N01 (a view of 1 row, or of 2) the part's First() finds N01, and each GoToRecord runs only AGR(N01) and
//   AGCR(N01), with no refill.
//   When it is another row (2nd or 3rd of 3, 13th or 25th of 25) the part shows no row. The first GoToRecord runs AGR(N01),
//   AGCR(N01) and then AGR, a refill and AGCR on every row from N02 to it, the refill reading the previous row in group 4 and
//   N01 in group 0. The second runs AGR(N01) with a refill (g4 = the row the card stood on), then the same walk again.
// Not measured: these views opened another way than the trapped Run; the part's First() of "PG PRC Card" on N01 alone does not
//   show whether GoToRecord ran (the logging card shows its triggers).
// BC versions: 27, 28, 29
table 91141 "PG PRC Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 91142 "PG PRC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Show Line"; Boolean) { }
        field(4; "Show Component Line"; Boolean) { }
        field(5; "Hide Line by Filter"; Boolean) { }
    }

    keys
    {
        key(PK; "Item No.", "Line No.") { Clustered = true; }
    }
}

// The part: its host fills it through Refill.
page 91143 "PG PRC Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    begin
        Rec.Reset();
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
        CurrPage.Update(false);
    end;
}

// The host with an empty OnAfterGetCurrRecord: the issue's card.
page 91144 "PG PRC Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91144 without OnAfterGetCurrRecord.
page 91145 "PG PRC Plain Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91144 with one more field, whose OnValidate is empty.
page 91146 "PG PRC Quiet Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
                field(OtherQty; OtherQty)
                {
                    ApplicationArea = All;
                    Caption = 'Other Quantity';

                    trigger OnValidate()
                    begin
                    end;
                }
            }
            part(Lines; "PG PRC Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
        OtherQty: Decimal;
}

// Page 91143 whose Refill does not call CurrPage.Update(false).
page 91147 "PG PRC Quiet Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    begin
        Rec.Reset();
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
    end;
}

// Page 91144 over page 91147.
page 91148 "PG PRC Quiet Lines Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Quiet Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91143 that logs, at each Refill, the link field's filter in filter groups 4 and 0 before and after Reset, and the count of
// rows its filters let through after the refill.
page 91149 "PG PRC Log Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('RF(' + PGPRCHost."No." + ')' + LinkFilters());
        Rec.Reset();
        PGPRCLog.Add('reset' + LinkFilters());
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
        PGPRCLog.Add('n=' + Format(Rec.Count()));
        CurrPage.Update(false);
    end;

    local procedure LinkFilters(): Text
    var
        Group4: Text;
        Group0: Text;
    begin
        Rec.FilterGroup(4);
        Group4 := Rec.GetFilter("Item No.");
        Rec.FilterGroup(0);
        Group0 := Rec.GetFilter("Item No.");
        exit('[g4=' + Group4 + ',g0=' + Group0 + ']');
    end;
}

// Page 91144 over page 91149, logging its row triggers and the field's OnValidate.
page 91150 "PG PRC Log Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    var
                        PGPRCLog: Codeunit "PG PRC Log";
                    begin
                        PGPRCLog.Add('VAL(' + Rec."No." + ')');
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Log Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('AGR(' + Rec."No." + ')');
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('AGCR(' + Rec."No." + ')');
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

codeunit 91151 "PG PRC Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Taken: Text;
    begin
        Taken := Entries;
        Entries := '';
        exit(Taken);
    end;
}

// Page 91150 without OnAfterGetCurrRecord.
page 91153 "PG PRC Log Plain Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    var
                        PGPRCLog: Codeunit "PG PRC Log";
                    begin
                        PGPRCLog.Add('VAL(' + Rec."No." + ')');
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Log Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('AGR(' + Rec."No." + ')');
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91144 whose refill on the row comes from an action instead of a field's OnValidate.
page 91154 "PG PRC Action Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PG PRC Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefillLines)
            {
                ApplicationArea = All;
                Caption = 'Refill Lines';

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
}

// Page 91143 whose Refill removes its filter on "Item No." before it filters on the Boolean fields.
page 91155 "PG PRC Open Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    begin
        Rec.Reset();
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Item No.");
        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
        CurrPage.Update(false);
    end;
}

// Page 91144 over page 91155.
page 91156 "PG PRC Open Lines Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Open Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91143 over the stored table.
page 91157 "PG PRC Stored Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    begin
        Rec.Reset();
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
        CurrPage.Update(false);
    end;
}

// Page 91144 over page 91157.
page 91158 "PG PRC Stored Lines Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Stored Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91144 with one more field, bound to Rec, before RequiredQty.
page 91159 "PG PRC Wide Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91143 whose Refill ends with CurrPage.Update(true).
page 91160 "PG PRC Save Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    begin
        Rec.Reset();
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
        CurrPage.Update(true);
    end;
}

// Page 91144 over page 91160.
page 91161 "PG PRC Save Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Save Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91149 whose Refill ends without CurrPage.Update(false) (review of corpus PR 1953: whether the part's Update or the
// host's refresh after the field's OnValidate sets the link again).
page 91162 "PG PRC Quiet Log Lines"
{
    PageType = ListPart;
    SourceTable = "PG PRC Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    procedure Refill(PGPRCHost: Record "PG PRC Host")
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('RF(' + PGPRCHost."No." + ')' + LinkFilters());
        Rec.Reset();
        PGPRCLog.Add('reset' + LinkFilters());
        Rec.SetRange("Item No.", PGPRCHost."No.");
        Rec.DeleteAll();

        Rec.Init();
        Rec."Item No." := PGPRCHost."No.";
        Rec."Line No." := 10000;
        Rec."Show Line" := true;
        Rec."Show Component Line" := true;
        Rec."Hide Line by Filter" := false;
        Rec.Insert();

        Rec.SetRange("Show Line", true);
        Rec.SetRange("Show Component Line", true);
        Rec.SetRange("Hide Line by Filter", false);
        PGPRCLog.Add('n=' + Format(Rec.Count()));
    end;

    local procedure LinkFilters(): Text
    var
        Group4: Text;
        Group0: Text;
    begin
        Rec.FilterGroup(4);
        Group4 := Rec.GetFilter("Item No.");
        Rec.FilterGroup(0);
        Group0 := Rec.GetFilter("Item No.");
        exit('[g4=' + Group4 + ',g0=' + Group0 + ']');
    end;
}

// Page 91150 over page 91162.
page 91163 "PG PRC Quiet Log Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    var
                        PGPRCLog: Codeunit "PG PRC Log";
                    begin
                        PGPRCLog.Add('VAL(' + Rec."No." + ')');
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Quiet Log Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('AGR(' + Rec."No." + ')');
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    trigger OnAfterGetCurrRecord()
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('AGCR(' + Rec."No." + ')');
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

// Page 91153 over page 91162.
page 91164 "PG PRC Quiet Log Plain Card"
{
    PageType = Card;
    SourceTable = "PG PRC Host";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(RequiredQty; RequiredQty)
                {
                    ApplicationArea = All;
                    Caption = 'Required Quantity';

                    trigger OnValidate()
                    var
                        PGPRCLog: Codeunit "PG PRC Log";
                    begin
                        PGPRCLog.Add('VAL(' + Rec."No." + ')');
                        CurrPage.Lines.Page.Refill(Rec);
                    end;
                }
            }
            part(Lines; "PG PRC Quiet Log Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No."),
                              "Show Line" = const(true),
                              "Show Component Line" = const(true);
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCLog.Add('AGR(' + Rec."No." + ')');
        if Rec."No." <> RefilledItemNo then begin
            RefilledItemNo := Rec."No.";
            CurrPage.Lines.Page.Refill(Rec);
        end;
    end;

    var
        RefilledItemNo: Code[20];
        RequiredQty: Decimal;
}

codeunit 91152 "PG PRC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NoRowTok: Label 'no row', Locked = true;

    local procedure Initialize()
    var
        PGPRCHost: Record "PG PRC Host";
        PGPRCRow: Record "PG PRC Row";
        PGPRCLog: Codeunit "PG PRC Log";
    begin
        PGPRCHost.DeleteAll();
        PGPRCRow.DeleteAll();
        PGPRCLog.Take();
        InsertHost('I1', 'Item one');
        InsertHost('I2', 'Item two');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        Assert.IsTrue(PGPRCCard.GoToRecord(Host('I2')), 'GoToRecord(I2)');
        Assert.AreEqual('I2', PGPRCCard."No.".Value(), 'The card stands on I2');
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'Card with OnAfterGetCurrRecord: the part''s First after the field refilled it on I1 and GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_NoRefillOnI1_PartFindsI2()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        Assert.IsTrue(PGPRCCard.GoToRecord(Host('I2')), 'GoToRecord(I2)');
        Assert.AreEqual('I2', FirstOf(PGPRCCard), 'Card with OnAfterGetCurrRecord: the part''s First after GoToRecord(I2) with nothing refilled on I1');
    end;

    [Test]
    procedure GoToRecord_PlainCard_RefillOnI1_PartFindsI2()
    var
        PGPRCPlainCard: TestPage "PG PRC Plain Card";
    begin
        Initialize();
        OpenPlainCard(PGPRCPlainCard);
        PGPRCPlainCard.RequiredQty.SetValue(5);
        Assert.IsTrue(PGPRCPlainCard.GoToRecord(Host('I2')), 'GoToRecord(I2)');
        Assert.AreEqual('I2', FirstOfPlain(PGPRCPlainCard), 'Card without OnAfterGetCurrRecord: the part''s First after the field refilled it on I1 and GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartGoToKeyI2False()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual('No', Format(PGPRCCard.Lines.GoToKey('I2', 10000)), 'The part''s GoToKey(I2, 10000) after the move');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartGoToKeyI1False()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual('No', Format(PGPRCCard.Lines.GoToKey('I1', 10000)), 'The part''s GoToKey(I1, 10000) after the move');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartLastFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
        Found: Text;
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Found := NoRowTok;
        if PGPRCCard.Lines.Last() then
            Found := PGPRCCard.Lines."Item No.".Value();
        Assert.AreEqual(NoRowTok, Found, 'The part''s Last after the move');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartFilterIsI2()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual('I2', PGPRCCard.Lines.Filter.GetFilter("Item No."), 'The part''s TestPage filter on Item No. after the move');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_ThenPrevious_PartFindsI1()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.IsTrue(PGPRCCard.Previous(), 'Previous back to I1');
        Assert.AreEqual('I1', PGPRCCard."No.".Value(), 'The card stands on I1');
        Assert.AreEqual('I1', FirstOf(PGPRCCard), 'The part''s First after the move to I2 and Previous back to I1');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_ThenGoToRecordAgain_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.IsTrue(PGPRCCard.GoToRecord(Host('I2')), 'GoToRecord(I2) again');
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The part''s First after GoToRecord(I2) twice');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_ThenRefillOnI2_PartFindsI2()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        PGPRCCard.RequiredQty.SetValue(6);
        Assert.AreEqual('I2', FirstOf(PGPRCCard), 'The part''s First after the move and the field again on I2');
    end;

    [Test]
    procedure Next_CurrRecCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        Assert.IsTrue(PGPRCCard.Next(), 'Next to I2');
        Assert.AreEqual('I2', PGPRCCard."No.".Value(), 'The card stands on I2');
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The part''s First after the field refilled it on I1 and a host Next to I2');
    end;

    [Test]
    procedure GoToKey_CurrRecCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        Assert.IsTrue(PGPRCCard.GoToKey('I2'), 'GoToKey(I2)');
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The part''s First after the field refilled it on I1 and a host GoToKey(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartReadBeforeMove_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        Assert.AreEqual('I1', FirstOf(PGPRCCard), 'The part''s First on I1 after the field refilled it');
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The part''s First after a read on I1 and GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_OpenEdit_RefillOnI1_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        PGPRCCard.OpenEdit();
        Assert.AreEqual('I1', PGPRCCard."No.".Value(), 'OpenEdit stands on I1');
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'OpenEdit: the part''s First after the field refilled it on I1 and GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_QuietCard_EmptyValidateOnI1_PartFindsI2()
    var
        PGPRCQuietCard: TestPage "PG PRC Quiet Card";
    begin
        Initialize();
        OpenQuietCard(PGPRCQuietCard);
        PGPRCQuietCard.OtherQty.SetValue(5);
        PGPRCQuietCard.GoToRecord(Host('I2'));
        Assert.AreEqual('I2', FirstOfQuiet(PGPRCQuietCard), 'A field with an empty OnValidate on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_QuietCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCQuietCard: TestPage "PG PRC Quiet Card";
    begin
        Initialize();
        OpenQuietCard(PGPRCQuietCard);
        PGPRCQuietCard.RequiredQty.SetValue(5);
        PGPRCQuietCard.GoToRecord(Host('I2'));
        Assert.AreEqual(NoRowTok, FirstOfQuiet(PGPRCQuietCard), 'The refilling field on I1 of the card with one more field, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_QuietLinesCard_RefillOnI1_PartFindsI2()
    var
        PGPRCQuietLinesCard: TestPage "PG PRC Quiet Lines Card";
    begin
        Initialize();
        OpenQuietLinesCard(PGPRCQuietLinesCard);
        PGPRCQuietLinesCard.RequiredQty.SetValue(5);
        PGPRCQuietLinesCard.GoToRecord(Host('I2'));
        Assert.AreEqual('I2', FirstOfQuietLines(PGPRCQuietLinesCard), 'A refill without CurrPage.Update(false) on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_QuietLinesCard_NoRefillOnI1_PartFindsI2()
    var
        PGPRCQuietLinesCard: TestPage "PG PRC Quiet Lines Card";
    begin
        Initialize();
        OpenQuietLinesCard(PGPRCQuietLinesCard);
        PGPRCQuietLinesCard.GoToRecord(Host('I2'));
        Assert.AreEqual('I2', FirstOfQuietLines(PGPRCQuietLinesCard), 'A refill without CurrPage.Update(false), nothing refilled on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_LogCard_RefillOnI1_LogsKeptView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;AGCR(I2);|first=no row:', Seen, 'Logging card: the triggers and link filters with the refill on I1');
    end;

    [Test]
    procedure GoToRecord_LogCard_NoRefillOnI1_LogsOpenView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=];reset[g4=,g0=];n=1;AGCR(I2);|first=I2:', Seen, 'Logging card: the triggers and link filters with nothing refilled on I1');
    end;

    [Test]
    procedure GoToRecord_LogPlainCard_RefillOnI1_LogsLastRefill()
    var
        PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCLogPlainCard.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogPlainCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        if PGPRCLogPlainCard.Lines.First() then
            Seen += '|first=' + PGPRCLogPlainCard.Lines."Item No.".Value() + ':' + PGPRCLog.Take()
        else
            Seen += '|first=' + NoRowTok + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|set:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|goto:AGR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I2:', Seen, 'Logging card without OnAfterGetCurrRecord: the triggers and link filters with the refill on I1');
    end;

    [Test]
    procedure GoToRecord_ActionCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCActionCard: TestPage "PG PRC Action Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Action Card";
        Found: Text;
    begin
        Initialize();
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCActionCard.Trap();
        CardPage.Run();
        PGPRCActionCard.RefillLines.Invoke();
        PGPRCActionCard.GoToRecord(Host('I2'));
        Found := NoRowTok;
        if PGPRCActionCard.Lines.First() then
            Found := PGPRCActionCard.Lines."Item No.".Value();
        Assert.AreEqual(NoRowTok, Found, 'A host action refilled the part on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_ThenThirdItem_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
    begin
        Initialize();
        InsertHost('I3', 'Item three');
        PGPRCHost.SetFilter("No.", 'I1|I2|I3');
        PGPRCHost.FindFirst();
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCCard.Trap();
        CardPage.Run();
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.IsTrue(PGPRCCard.GoToRecord(Host('I3')), 'GoToRecord(I3)');
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The part''s First after the refill on I1, GoToRecord(I2) and GoToRecord(I3)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_ThenThirdItemThenI1_PartFindsI1()
    var
        PGPRCCard: TestPage "PG PRC Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
    begin
        Initialize();
        InsertHost('I3', 'Item three');
        PGPRCHost.SetFilter("No.", 'I1|I2|I3');
        PGPRCHost.FindFirst();
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCCard.Trap();
        CardPage.Run();
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I3'));
        Assert.IsTrue(PGPRCCard.GoToRecord(Host('I1')), 'GoToRecord(I1)');
        Assert.AreEqual('I1', FirstOf(PGPRCCard), 'The part''s First after the refill on I1, GoToRecord(I3) and GoToRecord(I1)');
    end;

    [Test]
    procedure GoToRecord_OpenLinesCard_RefillOnI1_PartFindsI2()
    var
        PGPRCOpenLinesCard: TestPage "PG PRC Open Lines Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Open Lines Card";
        Found: Text;
    begin
        Initialize();
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCOpenLinesCard.Trap();
        CardPage.Run();
        PGPRCOpenLinesCard.RequiredQty.SetValue(5);
        PGPRCOpenLinesCard.GoToRecord(Host('I2'));
        Found := NoRowTok;
        if PGPRCOpenLinesCard.Lines.First() then
            Found := PGPRCOpenLinesCard.Lines."Item No.".Value();
        Assert.AreEqual('I2', Found, 'A refill that removes its Item No. filter on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_StoredLinesCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCStoredLinesCard: TestPage "PG PRC Stored Lines Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Stored Lines Card";
        Found: Text;
    begin
        Initialize();
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCStoredLinesCard.Trap();
        CardPage.Run();
        PGPRCStoredLinesCard.RequiredQty.SetValue(5);
        PGPRCStoredLinesCard.GoToRecord(Host('I2'));
        Found := NoRowTok;
        if PGPRCStoredLinesCard.Lines.First() then
            Found := PGPRCStoredLinesCard.Lines."Item No.".Value();
        Assert.AreEqual(NoRowTok, Found, 'A part over the stored table, refilled on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_WideCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCWideCard: TestPage "PG PRC Wide Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Wide Card";
        Found: Text;
    begin
        Initialize();
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCWideCard.Trap();
        CardPage.Run();
        PGPRCWideCard.RequiredQty.SetValue(5);
        PGPRCWideCard.GoToRecord(Host('I2'));
        Found := NoRowTok;
        if PGPRCWideCard.Lines.First() then
            Found := PGPRCWideCard.Lines."Item No.".Value();
        Assert.AreEqual(NoRowTok, Found, 'A card with one more field: the field refilled the part on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_SaveCard_RefillOnI1_PartFindsNoRow()
    var
        PGPRCSaveCard: TestPage "PG PRC Save Card";
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Save Card";
        Found: Text;
    begin
        Initialize();
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCSaveCard.Trap();
        CardPage.Run();
        PGPRCSaveCard.RequiredQty.SetValue(5);
        PGPRCSaveCard.GoToRecord(Host('I2'));
        Found := NoRowTok;
        if PGPRCSaveCard.Lines.First() then
            Found := PGPRCSaveCard.Lines."Item No.".Value();
        Assert.AreEqual(NoRowTok, Found, 'A refill ending with CurrPage.Update(true) on I1, then GoToRecord(I2)');
    end;

    [Test]
    procedure Previous_CurrRecCard_RefillOnI2_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.GoToRecord(Host('I2'));
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.Previous();
        Assert.AreEqual('I1', PGPRCCard."No.".Value(), 'Previous stands on I1');
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The field refilled the part on I2, then Previous to I1');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartNextFalse()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.IsFalse(PGPRCCard.Lines.Next(), 'The part''s Next after the field refilled it on I1 and GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartValueReadBeforeMove_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        Assert.AreEqual('I1', PGPRCCard.Lines."Item No.".Value(), 'The part stands on its I1 row after the refill');
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'A read of the part''s field before GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillOnI1_PartLastBeforeMove_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        Assert.IsTrue(PGPRCCard.Lines.Last(), 'The part''s Last finds its I1 row after the refill');
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The part''s Last before GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_CurrRecCard_RefillTwiceOnI1_PartFindsNoRow()
    var
        PGPRCCard: TestPage "PG PRC Card";
    begin
        Initialize();
        OpenCard(PGPRCCard);
        PGPRCCard.RequiredQty.SetValue(5);
        PGPRCCard.RequiredQty.SetValue(6);
        PGPRCCard.GoToRecord(Host('I2'));
        Assert.AreEqual(NoRowTok, FirstOf(PGPRCCard), 'The field set twice on I1, then GoToRecord(I2)');
    end;

    local procedure InsertHost(No: Code[20]; Description: Text[30])
    var
        PGPRCHost: Record "PG PRC Host";
    begin
        PGPRCHost."No." := No;
        PGPRCHost.Description := Description;
        PGPRCHost.Insert();
    end;

    local procedure Host(No: Code[20]) PGPRCHost: Record "PG PRC Host"
    begin
        PGPRCHost.Get(No);
    end;

    // The view I1|I2, standing on I1: what Page.Run gets before the TestPage traps it.
    local procedure ViewOnI1(var PGPRCHost: Record "PG PRC Host")
    begin
        PGPRCHost.SetFilter("No.", 'I1|I2');
        PGPRCHost.FindFirst();
    end;

    local procedure OpenCard(var PGPRCCard: TestPage "PG PRC Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure OpenPlainCard(var PGPRCPlainCard: TestPage "PG PRC Plain Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Plain Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCPlainCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCPlainCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure OpenQuietCard(var PGPRCQuietCard: TestPage "PG PRC Quiet Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Quiet Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCQuietCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCQuietCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure OpenQuietLinesCard(var PGPRCQuietLinesCard: TestPage "PG PRC Quiet Lines Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Quiet Lines Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCQuietLinesCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCQuietLinesCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure OpenLogCard(var PGPRCLogCard: TestPage "PG PRC Log Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCLogCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCLogCard."No.".Value(), 'The card opens on I1');
    end;

    // The part's "Item No." on its first row, or `no row` when First finds none.
    local procedure FirstOf(var PGPRCCard: TestPage "PG PRC Card"): Text
    begin
        if not PGPRCCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCCard.Lines."Item No.".Value());
    end;

    local procedure FirstOfPlain(var PGPRCPlainCard: TestPage "PG PRC Plain Card"): Text
    begin
        if not PGPRCPlainCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCPlainCard.Lines."Item No.".Value());
    end;

    local procedure FirstOfQuiet(var PGPRCQuietCard: TestPage "PG PRC Quiet Card"): Text
    begin
        if not PGPRCQuietCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCQuietCard.Lines."Item No.".Value());
    end;

    local procedure FirstOfQuietLines(var PGPRCQuietLinesCard: TestPage "PG PRC Quiet Lines Card"): Text
    begin
        if not PGPRCQuietLinesCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCQuietLinesCard.Lines."Item No.".Value());
    end;

    local procedure FirstOfLog(var PGPRCLogCard: TestPage "PG PRC Log Card"): Text
    begin
        if not PGPRCLogCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCLogCard.Lines."Item No.".Value());
    end;

    // Follow-up probe (al-runner issue 10260): when the logging cards set the part's link (group 4) again after a refill from
    //   the host field's OnValidate cleared it, and whether a move of the card with OnAfterGetCurrRecord sets the part's filters
    //   outside the link back to the view it opened with when no Update of the host's field kept one. One fact changed per cell
    //   against the logging cells above: the field set twice on I1 (each card), GoToRecord(I2) without a refill on I1 and then
    //   the field on I2 (each card), and the card with OnAfterGetCurrRecord opened by OpenEdit.

    [Test]
    procedure SetTwice_LogPlainCard_RefillOnI1_LogsSecondRefill()
    var
        PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogPlainCard(PGPRCLogPlainCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLogPlain(PGPRCLogPlainCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|set:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card without OnAfterGetCurrRecord: the field set twice on I1');
    end;

    [Test]
    procedure SetTwice_LogCard_RefillOnI1_LogsSecondRefill()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card: the field set twice on I1');
    end;

    [Test]
    procedure GoToRecord_LogCard_NoRefillOnI1_ThenSetOnI2_LogsOpenView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=];reset[g4=,g0=];n=1;AGCR(I2);|set:VAL(I2);RF(I2)[g4=I2,g0=];reset[g4=,g0=];n=1;|first=I2:', Seen, 'Logging card: GoToRecord(I2) with nothing refilled on I1, then the field on I2');
    end;

    [Test]
    procedure GoToRecord_LogPlainCard_NoRefillOnI1_ThenSetOnI2_LogsLastRefill()
    var
        PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogPlainCard(PGPRCLogPlainCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogPlainCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLogPlain(PGPRCLogPlainCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|goto:AGR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|set:VAL(I2);RF(I2)[g4=I2,g0=I2];reset[g4=,g0=];n=1;|first=I2:', Seen, 'Logging card without OnAfterGetCurrRecord: GoToRecord(I2) with nothing refilled on I1, then the field on I2');
    end;

    [Test]
    procedure OpenEdit_LogCard_SetOnI1_LogsOpenView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        PGPRCLogCard.OpenEdit();
        Seen := 'open:' + PGPRCLogCard."No.".Value() + ':' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:I1:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card opened by OpenEdit: the field on I1');
    end;

    // Review round 1 of al-runner PR 10320: a part control typed into before the first refill from the host field, on the
    //   trapped Run route (the field set twice on each logging card; the field on I1, then GoToRecord(I2) on the card with
    //   OnAfterGetCurrRecord), and on that card a GoToRecord onto the row it stands on after the refill and the move.

    [Test]
    procedure SetTwice_LogPlainCard_PartWriteFirst_LogsSecondRefill()
    var
        PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogPlainCard(PGPRCLogPlainCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogPlainCard.Lines."Line No.".SetValue(20000);
        Seen += '|write:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLogPlain(PGPRCLogPlainCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|write:|set:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card without OnAfterGetCurrRecord: a part control typed into, then the field set twice on I1');
    end;

    [Test]
    procedure SetTwice_LogCard_PartWriteFirst_LogsSecondRefill()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.Lines."Line No.".SetValue(20000);
        Seen += '|write:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|write:|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card: a part control typed into, then the field set twice on I1');
    end;

    [Test]
    procedure GoToRecord_LogCard_PartWriteFirst_RefillOnI1_LogsKeptView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.Lines."Line No.".SetValue(20000);
        Seen += '|write:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|write:|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;AGCR(I2);|first=no row:', Seen, 'Logging card: a part control typed into, then the field on I1 and GoToRecord(I2)');
    end;

    [Test]
    procedure GoToRecord_LogCard_RefillOnI1_ThenGoToRecordAgain_LogsRowTriggersAgain()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|again:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;AGCR(I2);|again:AGR(I1);RF(I1)[g4=I2,g0=I1];reset[g4=,g0=];n=1;AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;AGCR(I2);|first=no row:', Seen, 'Logging card: the field on I1, GoToRecord(I2), then GoToRecord(I2) again');
    end;

    // The same cells with the part's own value (10000) typed into its "Line No.", so the part row does not change.

    [Test]
    procedure SetTwice_LogPlainCard_PartSameValueFirst_LogsSecondRefill()
    var
        PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogPlainCard(PGPRCLogPlainCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogPlainCard.Lines."Line No.".SetValue(10000);
        Seen += '|same:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLogPlain(PGPRCLogPlainCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|same:|set:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card without OnAfterGetCurrRecord: its own value typed into a part control, then the field set twice on I1');
    end;

    [Test]
    procedure SetTwice_LogCard_PartSameValueFirst_LogsSecondRefill()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.Lines."Line No.".SetValue(10000);
        Seen += '|same:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|same:|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card: its own value typed into a part control, then the field set twice on I1');
    end;

    [Test]
    procedure GoToRecord_LogCard_PartSameValueFirst_RefillOnI1_LogsKeptView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.Lines."Line No.".SetValue(10000);
        Seen += '|same:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|same:|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;AGCR(I2);|first=no row:', Seen, 'Logging card: its own value typed into a part control, then the field on I1 and GoToRecord(I2)');
    end;

    // The same cells with the host row's own key ('I1') typed into the part's link field "Item No.", so the part row does not
    //   change (review of al-runner PR 10320).

    [Test]
    procedure SetTwice_LogPlainCard_PartLinkValueFirst_LogsSecondRefill()
    var
        PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogPlainCard(PGPRCLogPlainCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogPlainCard.Lines."Item No.".SetValue('I1');
        Seen += '|link:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogPlainCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLogPlain(PGPRCLogPlainCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|link:|set:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card without OnAfterGetCurrRecord: the host row key typed into the part link field, then the field set twice on I1');
    end;

    [Test]
    procedure SetTwice_LogCard_PartLinkValueFirst_LogsSecondRefill()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.Lines."Item No.".SetValue('I1');
        Seen += '|link:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|link:|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=I1];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card: the host row key typed into the part link field, then the field set twice on I1');
    end;

    [Test]
    procedure GoToRecord_LogCard_PartLinkValueFirst_RefillOnI1_LogsKeptView()
    var
        PGPRCLogCard: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenLogCard(PGPRCLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCLogCard.Lines."Item No.".SetValue('I1');
        Seen += '|link:' + PGPRCLog.Take();
        PGPRCLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCLogCard.GoToRecord(Host('I2'));
        Seen += '|goto:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfLog(PGPRCLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|link:|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|goto:AGR(I1);AGCR(I1);AGR(I2);RF(I2)[g4=I1,g0=I1];reset[g4=,g0=];n=1;AGCR(I2);|first=no row:', Seen, 'Logging card: the host row key typed into the part link field, then the field on I1 and GoToRecord(I2)');
    end;

    // Review of corpus PR 1953: the field set twice on I1 on each logging card over page 91162, whose refill runs no
    //   CurrPage.Update(false); whether the second refill still reads the link in group 4.

    [Test]
    procedure SetTwice_QuietLogPlainCard_RefillOnI1_LogsSecondRefill()
    var
        PGPRCQuietLogPlainCard: TestPage "PG PRC Quiet Log Plain Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenQuietLogPlainCard(PGPRCQuietLogPlainCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCQuietLogPlainCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCQuietLogPlainCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfQuietLogPlain(PGPRCQuietLogPlainCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card without OnAfterGetCurrRecord over a refill without Update: the field set twice on I1');
    end;

    [Test]
    procedure SetTwice_QuietLogCard_RefillOnI1_LogsSecondRefill()
    var
        PGPRCQuietLogCard: TestPage "PG PRC Quiet Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
    begin
        Initialize();
        OpenQuietLogCard(PGPRCQuietLogCard);
        Seen := 'open:' + PGPRCLog.Take();
        PGPRCQuietLogCard.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        PGPRCQuietLogCard.RequiredQty.SetValue(6);
        Seen += '|set2:' + PGPRCLog.Take();
        Seen += '|first=' + FirstOfQuietLog(PGPRCQuietLogCard) + ':' + PGPRCLog.Take();
        Assert.AreEqual('open:AGR(I1);RF(I1)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(I1);|set:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|set2:VAL(I1);RF(I1)[g4=I1,g0=];reset[g4=,g0=];n=1;|first=I1:', Seen, 'Logging card over a refill without Update: the field set twice on I1');
    end;

    local procedure OpenLogPlainCard(var PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Plain Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCLogPlainCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCLogPlainCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure FirstOfLogPlain(var PGPRCLogPlainCard: TestPage "PG PRC Log Plain Card"): Text
    begin
        if not PGPRCLogPlainCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCLogPlainCard.Lines."Item No.".Value());
    end;

    local procedure OpenQuietLogCard(var PGPRCQuietLogCard: TestPage "PG PRC Quiet Log Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Quiet Log Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCQuietLogCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCQuietLogCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure OpenQuietLogPlainCard(var PGPRCQuietLogPlainCard: TestPage "PG PRC Quiet Log Plain Card")
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Quiet Log Plain Card";
    begin
        ViewOnI1(PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        PGPRCQuietLogPlainCard.Trap();
        CardPage.Run();
        Assert.AreEqual('I1', PGPRCQuietLogPlainCard."No.".Value(), 'The card opens on I1');
    end;

    local procedure FirstOfQuietLog(var PGPRCQuietLogCard: TestPage "PG PRC Quiet Log Card"): Text
    begin
        if not PGPRCQuietLogCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCQuietLogCard.Lines."Item No.".Value());
    end;

    local procedure FirstOfQuietLogPlain(var PGPRCQuietLogPlainCard: TestPage "PG PRC Quiet Log Plain Card"): Text
    begin
        if not PGPRCQuietLogPlainCard.Lines.First() then
            exit(NoRowTok);
        exit(PGPRCQuietLogPlainCard.Lines."Item No.".Value());
    end;

    // GoToRecord twice to one row of a view of 1, 2, 3 or 25 rows: the card opens on N01 and the field refills the part first.
    //   The second row of two is held by GoToRecord_CurrRecCard_RefillOnI1_ThenGoToRecordAgain_PartFindsNoRow and
    //   GoToRecord_LogCard_RefillOnI1_ThenGoToRecordAgain_LogsRowTriggersAgain.

    local procedure InitializeRows(Rows: Integer; var PGPRCHost: Record "PG PRC Host")
    var
        Index: Integer;
    begin
        Initialize();
        PGPRCHost.DeleteAll();
        for Index := 1 to Rows do
            InsertHost(RowNo(Index), 'Item');
        PGPRCHost.SetRange("No.", RowNo(1), RowNo(Rows));
        PGPRCHost.FindFirst();
    end;

    local procedure RowNo(Index: Integer): Code[20]
    begin
        if Index < 10 then
            exit('N0' + Format(Index));
        exit('N' + Format(Index));
    end;

    [Test]
    procedure GoToRecordAgain_CurrRecCard_OneRow_PartFirst()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
        Card: TestPage "PG PRC Card";
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(1, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Card.RequiredQty.SetValue(5);
        Moved := Card.GoToRecord(Host(RowNo(1)));
        MovedAgain := Card.GoToRecord(Host(RowNo(1)));
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N01', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual('N01', Shown, 'the part''s First() after GoToRecord twice');
    end;

    [Test]
    procedure GoToRecordAgain_CurrRecCard_TwoRows_First_PartFirst()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
        Card: TestPage "PG PRC Card";
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(2, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Card.RequiredQty.SetValue(5);
        Moved := Card.GoToRecord(Host(RowNo(1)));
        MovedAgain := Card.GoToRecord(Host(RowNo(1)));
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N01', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual('N01', Shown, 'the part''s First() after GoToRecord twice');
    end;

    [Test]
    procedure GoToRecordAgain_CurrRecCard_ThreeRows_Second_PartFirst()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
        Card: TestPage "PG PRC Card";
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(3, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Card.RequiredQty.SetValue(5);
        Moved := Card.GoToRecord(Host(RowNo(2)));
        MovedAgain := Card.GoToRecord(Host(RowNo(2)));
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N02', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
    end;

    [Test]
    procedure GoToRecordAgain_CurrRecCard_ThreeRows_Third_PartFirst()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
        Card: TestPage "PG PRC Card";
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(3, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Card.RequiredQty.SetValue(5);
        Moved := Card.GoToRecord(Host(RowNo(3)));
        MovedAgain := Card.GoToRecord(Host(RowNo(3)));
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N03', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
    end;

    [Test]
    procedure GoToRecordAgain_CurrRecCard_ManyRows_Middle_PartFirst()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
        Card: TestPage "PG PRC Card";
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(25, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Card.RequiredQty.SetValue(5);
        Moved := Card.GoToRecord(Host(RowNo(13)));
        MovedAgain := Card.GoToRecord(Host(RowNo(13)));
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N13', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
    end;

    [Test]
    procedure GoToRecordAgain_CurrRecCard_ManyRows_Last_PartFirst()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Card";
        Card: TestPage "PG PRC Card";
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(25, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Card.RequiredQty.SetValue(5);
        Moved := Card.GoToRecord(Host(RowNo(25)));
        MovedAgain := Card.GoToRecord(Host(RowNo(25)));
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N25', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
    end;

    [Test]
    procedure GoToRecordAgain_LogCard_OneRow_Logs()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
        Card: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(1, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        Card.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Moved := Card.GoToRecord(Host(RowNo(1)));
        Seen += '|goto:' + PGPRCLog.Take();
        MovedAgain := Card.GoToRecord(Host(RowNo(1)));
        Seen += '|again:' + PGPRCLog.Take();
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N01', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual('N01', Shown, 'the part''s First() after GoToRecord twice');
        Assert.AreEqual('open:AGR(N01);RF(N01)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(N01);|set:VAL(N01);RF(N01)[g4=N01,g0=];reset[g4=,g0=];n=1;|goto:AGR(N01);AGCR(N01);|again:AGR(N01);AGCR(N01);|first:', Seen + '|first:' + PGPRCLog.Take(), 'the host''s triggers and the part''s refills at each step');
    end;

    [Test]
    procedure GoToRecordAgain_LogCard_TwoRows_First_Logs()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
        Card: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(2, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        Card.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Moved := Card.GoToRecord(Host(RowNo(1)));
        Seen += '|goto:' + PGPRCLog.Take();
        MovedAgain := Card.GoToRecord(Host(RowNo(1)));
        Seen += '|again:' + PGPRCLog.Take();
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N01', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual('N01', Shown, 'the part''s First() after GoToRecord twice');
        Assert.AreEqual('open:AGR(N01);RF(N01)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(N01);|set:VAL(N01);RF(N01)[g4=N01,g0=];reset[g4=,g0=];n=1;|goto:AGR(N01);AGCR(N01);|again:AGR(N01);AGCR(N01);|first:', Seen + '|first:' + PGPRCLog.Take(), 'the host''s triggers and the part''s refills at each step');
    end;

    [Test]
    procedure GoToRecordAgain_LogCard_ThreeRows_Second_Logs()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
        Card: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(3, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        Card.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Moved := Card.GoToRecord(Host(RowNo(2)));
        Seen += '|goto:' + PGPRCLog.Take();
        MovedAgain := Card.GoToRecord(Host(RowNo(2)));
        Seen += '|again:' + PGPRCLog.Take();
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N02', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
        Assert.AreEqual('open:AGR(N01);RF(N01)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(N01);|set:VAL(N01);RF(N01)[g4=N01,g0=];reset[g4=,g0=];n=1;|goto:AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);|again:AGR(N01);RF(N01)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);|first:', Seen + '|first:' + PGPRCLog.Take(), 'the host''s triggers and the part''s refills at each step');
    end;

    [Test]
    procedure GoToRecordAgain_LogCard_ThreeRows_Third_Logs()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
        Card: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(3, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        Card.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Moved := Card.GoToRecord(Host(RowNo(3)));
        Seen += '|goto:' + PGPRCLog.Take();
        MovedAgain := Card.GoToRecord(Host(RowNo(3)));
        Seen += '|again:' + PGPRCLog.Take();
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N03', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
        Assert.AreEqual('open:AGR(N01);RF(N01)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(N01);|set:VAL(N01);RF(N01)[g4=N01,g0=];reset[g4=,g0=];n=1;|goto:AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);AGR(N03);RF(N03)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGCR(N03);|again:AGR(N01);RF(N01)[g4=N03,g0=N01];reset[g4=,g0=];n=1;AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);AGR(N03);RF(N03)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGCR(N03);|first:', Seen + '|first:' + PGPRCLog.Take(), 'the host''s triggers and the part''s refills at each step');
    end;

    [Test]
    procedure GoToRecordAgain_LogCard_ManyRows_Middle_Logs()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
        Card: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(25, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        Card.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Moved := Card.GoToRecord(Host(RowNo(13)));
        Seen += '|goto:' + PGPRCLog.Take();
        MovedAgain := Card.GoToRecord(Host(RowNo(13)));
        Seen += '|again:' + PGPRCLog.Take();
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N13', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
        Assert.AreEqual('open:AGR(N01);RF(N01)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(N01);|set:VAL(N01);RF(N01)[g4=N01,g0=];reset[g4=,g0=];n=1;|goto:AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);AGR(N03);RF(N03)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGCR(N03);AGR(N04);RF(N04)[g4=N03,g0=N01];reset[g4=,g0=];n=1;AGCR(N04);AGR(N05);RF(N05)[g4=N04,g0=N01];reset[g4=,g0=];n=1;AGCR(N05);AGR(N06);RF(N06)[g4=N05,g0=N01];reset[g4=,g0=];n=1;AGCR(N06);AGR(N07);RF(N07)[g4=N06,g0=N01];reset[g4=,g0=];n=1;AGCR(N07);AGR(N08);RF(N08)[g4=N07,g0=N01];reset[g4=,g0=];n=1;AGCR(N08);AGR(N09);RF(N09)[g4=N08,g0=N01];reset[g4=,g0=];n=1;AGCR(N09);AGR(N10);RF(N10)[g4=N09,g0=N01];reset[g4=,g0=];n=1;AGCR(N10);AGR(N11);RF(N11)[g4=N10,g0=N01];reset[g4=,g0=];n=1;AGCR(N11);AGR(N12);RF(N12)[g4=N11,g0=N01];reset[g4=,g0=];n=1;AGCR(N12);AGR(N13);RF(N13)[g4=N12,g0=N01];reset[g4=,g0=];n=1;AGCR(N13);|again:AGR(N01);RF(N01)[g4=N13,g0=N01];reset[g4=,g0=];n=1;AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);AGR(N03);RF(N03)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGCR(N03);AGR(N04);RF(N04)[g4=N03,g0=N01];reset[g4=,g0=];n=1;AGCR(N04);AGR(N05);RF(N05)[g4=N04,g0=N01];reset[g4=,g0=];n=1;AGCR(N05);AGR(N06);RF(N06)[g4=N05,g0=N01];reset[g4=,g0=];n=1;AGCR(N06);AGR(N07);RF(N07)[g4=N06,g0=N01];reset[g4=,g0=];n=1;AGCR(N07);AGR(N08);RF(N08)[g4=N07,g0=N01];reset[g4=,g0=];n=1;AGCR(N08);AGR(N09);RF(N09)[g4=N08,g0=N01];reset[g4=,g0=];n=1;AGCR(N09);AGR(N10);RF(N10)[g4=N09,g0=N01];reset[g4=,g0=];n=1;AGCR(N10);AGR(N11);RF(N11)[g4=N10,g0=N01];reset[g4=,g0=];n=1;AGCR(N11);AGR(N12);RF(N12)[g4=N11,g0=N01];reset[g4=,g0=];n=1;AGCR(N12);AGR(N13);RF(N13)[g4=N12,g0=N01];reset[g4=,g0=];n=1;AGCR(N13);|first:', Seen + '|first:' + PGPRCLog.Take(), 'the host''s triggers and the part''s refills at each step');
    end;

    [Test]
    procedure GoToRecordAgain_LogCard_ManyRows_Last_Logs()
    var
        PGPRCHost: Record "PG PRC Host";
        CardPage: Page "PG PRC Log Card";
        Card: TestPage "PG PRC Log Card";
        PGPRCLog: Codeunit "PG PRC Log";
        Seen: Text;
        Moved: Boolean;
        MovedAgain: Boolean;
        Shown: Text;
    begin
        InitializeRows(25, PGPRCHost);
        CardPage.SetTableView(PGPRCHost);
        CardPage.SetRecord(PGPRCHost);
        Card.Trap();
        CardPage.Run();
        Seen := 'open:' + PGPRCLog.Take();
        Card.RequiredQty.SetValue(5);
        Seen += '|set:' + PGPRCLog.Take();
        Moved := Card.GoToRecord(Host(RowNo(25)));
        Seen += '|goto:' + PGPRCLog.Take();
        MovedAgain := Card.GoToRecord(Host(RowNo(25)));
        Seen += '|again:' + PGPRCLog.Take();
        Shown := NoRowTok;
        if Card.Lines.First() then
            Shown := Card.Lines."Item No.".Value();
        Assert.IsTrue(Moved, 'the first GoToRecord');
        Assert.IsTrue(MovedAgain, 'the GoToRecord again');
        Assert.AreEqual('N25', Card."No.".Value(), 'the host''s row after the step');
        Assert.AreEqual(NoRowTok, Shown, 'the part''s First() after GoToRecord twice');
        Assert.AreEqual('open:AGR(N01);RF(N01)[g4=,g0=];reset[g4=,g0=];n=1;AGCR(N01);|set:VAL(N01);RF(N01)[g4=N01,g0=];reset[g4=,g0=];n=1;|goto:AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);AGR(N03);RF(N03)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGCR(N03);AGR(N04);RF(N04)[g4=N03,g0=N01];reset[g4=,g0=];n=1;AGCR(N04);AGR(N05);RF(N05)[g4=N04,g0=N01];reset[g4=,g0=];n=1;AGCR(N05);AGR(N06);RF(N06)[g4=N05,g0=N01];reset[g4=,g0=];n=1;AGCR(N06);AGR(N07);RF(N07)[g4=N06,g0=N01];reset[g4=,g0=];n=1;AGCR(N07);AGR(N08);RF(N08)[g4=N07,g0=N01];reset[g4=,g0=];n=1;AGCR(N08);AGR(N09);RF(N09)[g4=N08,g0=N01];reset[g4=,g0=];n=1;AGCR(N09);AGR(N10);RF(N10)[g4=N09,g0=N01];reset[g4=,g0=];n=1;AGCR(N10);AGR(N11);RF(N11)[g4=N10,g0=N01];reset[g4=,g0=];n=1;AGCR(N11);AGR(N12);RF(N12)[g4=N11,g0=N01];reset[g4=,g0=];n=1;AGCR(N12);AGR(N13);RF(N13)[g4=N12,g0=N01];reset[g4=,g0=];n=1;AGCR(N13);AGR(N14);RF(N14)[g4=N13,g0=N01];reset[g4=,g0=];n=1;AGCR(N14);AGR(N15);RF(N15)[g4=N14,g0=N01];reset[g4=,g0=];n=1;AGCR(N15);AGR(N16);RF(N16)[g4=N15,g0=N01];reset[g4=,g0=];n=1;AGCR(N16);AGR(N17);RF(N17)[g4=N16,g0=N01];reset[g4=,g0=];n=1;AGCR(N17);AGR(N18);RF(N18)[g4=N17,g0=N01];reset[g4=,g0=];n=1;AGCR(N18);AGR(N19);RF(N19)[g4=N18,g0=N01];reset[g4=,g0=];n=1;AGCR(N19);AGR(N20);RF(N20)[g4=N19,g0=N01];reset[g4=,g0=];n=1;AGCR(N20);AGR(N21);RF(N21)[g4=N20,g0=N01];reset[g4=,g0=];n=1;AGCR(N21);AGR(N22);RF(N22)[g4=N21,g0=N01];reset[g4=,g0=];n=1;AGCR(N22);AGR(N23);RF(N23)[g4=N22,g0=N01];reset[g4=,g0=];n=1;AGCR(N23);AGR(N24);RF(N24)[g4=N23,g0=N01];reset[g4=,g0=];n=1;AGCR(N24);AGR(N25);RF(N25)[g4=N24,g0=N01];reset[g4=,g0=];n=1;AGCR(N25);|again:AGR(N01);RF(N01)[g4=N25,g0=N01];reset[g4=,g0=];n=1;AGR(N01);AGCR(N01);AGR(N02);RF(N02)[g4=N01,g0=N01];reset[g4=,g0=];n=1;AGCR(N02);AGR(N03);RF(N03)[g4=N02,g0=N01];reset[g4=,g0=];n=1;AGCR(N03);AGR(N04);RF(N04)[g4=N03,g0=N01];reset[g4=,g0=];n=1;AGCR(N04);AGR(N05);RF(N05)[g4=N04,g0=N01];reset[g4=,g0=];n=1;AGCR(N05);AGR(N06);RF(N06)[g4=N05,g0=N01];reset[g4=,g0=];n=1;AGCR(N06);AGR(N07);RF(N07)[g4=N06,g0=N01];reset[g4=,g0=];n=1;AGCR(N07);AGR(N08);RF(N08)[g4=N07,g0=N01];reset[g4=,g0=];n=1;AGCR(N08);AGR(N09);RF(N09)[g4=N08,g0=N01];reset[g4=,g0=];n=1;AGCR(N09);AGR(N10);RF(N10)[g4=N09,g0=N01];reset[g4=,g0=];n=1;AGCR(N10);AGR(N11);RF(N11)[g4=N10,g0=N01];reset[g4=,g0=];n=1;AGCR(N11);AGR(N12);RF(N12)[g4=N11,g0=N01];reset[g4=,g0=];n=1;AGCR(N12);AGR(N13);RF(N13)[g4=N12,g0=N01];reset[g4=,g0=];n=1;AGCR(N13);AGR(N14);RF(N14)[g4=N13,g0=N01];reset[g4=,g0=];n=1;AGCR(N14);AGR(N15);RF(N15)[g4=N14,g0=N01];reset[g4=,g0=];n=1;AGCR(N15);AGR(N16);RF(N16)[g4=N15,g0=N01];reset[g4=,g0=];n=1;AGCR(N16);AGR(N17);RF(N17)[g4=N16,g0=N01];reset[g4=,g0=];n=1;AGCR(N17);AGR(N18);RF(N18)[g4=N17,g0=N01];reset[g4=,g0=];n=1;AGCR(N18);AGR(N19);RF(N19)[g4=N18,g0=N01];reset[g4=,g0=];n=1;AGCR(N19);AGR(N20);RF(N20)[g4=N19,g0=N01];reset[g4=,g0=];n=1;AGCR(N20);AGR(N21);RF(N21)[g4=N20,g0=N01];reset[g4=,g0=];n=1;AGCR(N21);AGR(N22);RF(N22)[g4=N21,g0=N01];reset[g4=,g0=];n=1;AGCR(N22);AGR(N23);RF(N23)[g4=N22,g0=N01];reset[g4=,g0=];n=1;AGCR(N23);AGR(N24);RF(N24)[g4=N23,g0=N01];reset[g4=,g0=];n=1;AGCR(N24);AGR(N25);RF(N25)[g4=N24,g0=N01];reset[g4=,g0=];n=1;AGCR(N25);|first:', Seen + '|first:' + PGPRCLog.Take(), 'the host''s triggers and the part''s refills at each step');
    end;
}
