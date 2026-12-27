// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-saverecord-method
// Scope: in-scope
// local object: the page triggers of the part, its field triggers and two page extensions are what is under test
// Fixtures used: Probe Observer (codeunit 69160); own tables 92810 and 76731, log codeunit 76732, pages 76733 and 76734, page extensions
//   76735 and 76736, test codeunit 76737; pages and page extensions 79022 to 79035
// Probe (al-runner issues 7403 and 6924): what xRec a page extension's OnAfterValidate reads after a row is stored inside a control
//   validation, on a ListPart (AutoSplitKey, DelayedInsert) of a Document page when the PART HAS PAGE TRIGGERS (OnAfterGetRecord,
//   OnNewRecord, OnAfterGetCurrRecord). XRecAfterUpdateInPart.al measures the same part without page triggers.
//   One page extension has OnBeforeValidate and OnAfterValidate on the quantity fields; another has an OnAfterValidate on "No." that
//   calls CurrPage.SaveRecord() (to insert the line before the delayed insert would). The quantity control's own OnValidate calls
//   CurrPage.SaveRecord() (Qty), CurrPage.Update() (Qty2) or nothing (Qty3).
//   Cells: a new line of a host opened with OpenNew; a new line below stored lines of a host opened with OpenEdit; a stored line;
//   "No." (with the SaveRecord) or Ref (without) set before the quantity.
//   A log entry is '<where> <field> rec=<Rec.field> xrec=<xRec.field> xline=<xRec."Line No."> line=<Rec."Line No.">'.
// Measured by the corpus CI matrix (BC 27.5, 28.5, 29.0, run 43078862011); the values are the same on all three.
// Second part (79022 to 79035, tests Eight_* to NewModify_*; al-runner issue 6924): the same question when the part has MORE page triggers,
//   as the lines part of an order page has: OnInit, OnOpenPage, OnFindRecord, OnAfterGetRecord, OnAfterGetCurrRecord, OnNewRecord,
//   OnModifyRecord and OnDeleteRecord (Eight). EightExt: its page extension also has OnOpenPage, OnAfterGetRecord and
//   OnAfterGetCurrRecord, and its OnAfterValidate reads xRec through a procedure of the base page ('totals'). OpenFind and NewModify
//   have only a part of the eight. The host is a Document without triggers (QuietHost) or with seven (TriggerHost).
//   NewDoc: OpenNew. NewLine: a new line below two stored lines. StoredLine: the first stored line. Ref is set first, or "No." whose
//   OnValidate calls CurrPage.SaveRecord() (NoFirst). The quantity control calls SaveRecord, Update(true) or nothing.
//   Not measured: OnValidate, OnInsert or OnModify triggers of the table, a part on another host type.
//   Results (BC 27.5, 28.5 and 29.0, the same on all three): the page triggers of the part and of the host do not change the xRec. In
//   all cells OnAfterValidate of the page extension reads the xRec that OnValidate of the control read, also after
//   CurrPage.SaveRecord() or CurrPage.Update(true) stored the row in between: on a new line that was not stored before, xRec still has
//   Line No. 0 while Rec already has its new Line No. Only the next change of the quantity reads the stored row as xRec.
// BC versions: 27, 28, 29

table 76731 "PXT Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "No."; Code[20]) { }
        field(4; Ref; Code[20]) { }
        field(5; Qty; Integer) { }
        field(6; Qty2; Integer) { }
        field(7; Qty3; Integer) { }
    }

    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }
}

codeunit 76732 "PXT Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(Line: Text)
    begin
        Log += Line + '; ';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Log;
        Log := '';
        exit(Result);
    end;

    procedure Entry(Where: Text; FieldName: Text; RecValue: Integer; XRecValue: Integer; Line: Record "PXT Line"; XLine: Record "PXT Line")
    begin
        Add(Where + ' ' + FieldName + ' rec=' + Format(RecValue) + ' xrec=' + Format(XRecValue) + ' xline=' + Format(XLine."Line No.") + ' line=' + Format(Line."Line No."));
    end;
}

page 76733 "PXT Lines"
{
    PageType = ListPart;
    SourceTable = "PXT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
                        CurrPage.SaveRecord();
                    end;
                }
                field(Qty2; Rec.Qty2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
                        CurrPage.Update();
                    end;
                }
                field(Qty3; Rec.Qty3)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr line=' + Format(Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new xline=' + Format(xRec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr line=' + Format(Rec."Line No.") + ' xline=' + Format(xRec."Line No."));
    end;
}

page 76734 "PXT Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXT Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

pageextension 76735 "PXT Lines Qty Ext" extends "PXT Lines"
{
    layout
    {
        modify(Qty)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;
        }
        modify(Qty2)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;
        }
        modify(Qty3)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;
        }
    }

    var
        Log: Codeunit "PXT Log";
}

pageextension 76736 "PXT Lines Save Ext" extends "PXT Lines"
{
    layout
    {
        modify("No.")
        {
            trigger OnAfterValidate()
            begin
                Log.Add('after No. line=' + Format(Rec."Line No.") + ' save');
                CurrPage.SaveRecord();
            end;
        }
    }

    var
        Log: Codeunit "PXT Log";
}

page 79022 "PXE Eight Lines"
{
    PageType = ListPart;
    SourceTable = "PXT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('base No. line=' + Format(Rec."Line No.") + ' save');
                        CurrPage.SaveRecord();
                    end;
                }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
                        CurrPage.SaveRecord();
                    end;
                }
                field(Qty2; Rec.Qty2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
                        CurrPage.Update(true);
                    end;
                }
                field(Qty3; Rec.Qty3)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('find ' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr line=' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr line=' + Format(Rec."Line No.") + ' xline=' + Format(xRec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new xline=' + Format(xRec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify qty=' + Format(Rec.Qty) + '/' + Format(Rec.Qty2) + '/' + Format(Rec.Qty3) + ' xqty=' + Format(xRec.Qty) + '/' + Format(xRec.Qty2) + '/' + Format(xRec.Qty3) + ' xline=' + Format(xRec."Line No."));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        Log.Add('delete');
    end;
}

pageextension 79023 "PXE Eight Lines Ext" extends "PXE Eight Lines"
{
    layout
    {
        modify(Qty)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;
        }
        modify(Qty2)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;
        }
        modify(Qty3)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;
        }
    }

    var
        Log: Codeunit "PXT Log";
}

page 79024 "PXE Eight Ext Lines"
{
    PageType = ListPart;
    SourceTable = "PXT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('base No. line=' + Format(Rec."Line No.") + ' save');
                        CurrPage.SaveRecord();
                    end;
                }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
                        CurrPage.SaveRecord();
                    end;
                }
                field(Qty2; Rec.Qty2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
                        CurrPage.Update(true);
                    end;
                }
                field(Qty3; Rec.Qty3)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('find ' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr line=' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr line=' + Format(Rec."Line No.") + ' xline=' + Format(xRec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new xline=' + Format(xRec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify qty=' + Format(Rec.Qty) + '/' + Format(Rec.Qty2) + '/' + Format(Rec.Qty3) + ' xqty=' + Format(xRec.Qty) + '/' + Format(xRec.Qty2) + '/' + Format(xRec.Qty3) + ' xline=' + Format(xRec."Line No."));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        Log.Add('delete');
    end;

    procedure ShowTotals(FieldName: Text)
    begin
        Log.Entry('totals', FieldName, Rec.Qty + Rec.Qty2 + Rec.Qty3, xRec.Qty + xRec.Qty2 + xRec.Qty3, Rec, xRec);
    end;
}

pageextension 79025 "PXE Eight Ext Lines Ext" extends "PXE Eight Ext Lines"
{
    layout
    {
        modify(Qty)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                ShowTotals('Qty');
            end;
        }
        modify(Qty2)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                ShowTotals('Qty2');
            end;
        }
        modify(Qty3)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                ShowTotals('Qty3');
            end;
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnOpenPage()
    begin
        Log.Add('ext open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('ext agr line=' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('ext agcr line=' + Format(Rec."Line No."));
    end;
}

page 79026 "PXE Open Find Lines"
{
    PageType = ListPart;
    SourceTable = "PXT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('base No. line=' + Format(Rec."Line No.") + ' save');
                        CurrPage.SaveRecord();
                    end;
                }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
                        CurrPage.SaveRecord();
                    end;
                }
                field(Qty2; Rec.Qty2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
                        CurrPage.Update(true);
                    end;
                }
                field(Qty3; Rec.Qty3)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('find ' + Which);
        exit(Rec.Find(Which));
    end;
}

pageextension 79027 "PXE Open Find Lines Ext" extends "PXE Open Find Lines"
{
    layout
    {
        modify(Qty)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;
        }
        modify(Qty2)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;
        }
        modify(Qty3)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;
        }
    }

    var
        Log: Codeunit "PXT Log";
}

page 79028 "PXE New Modify Lines"
{
    PageType = ListPart;
    SourceTable = "PXT Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('base No. line=' + Format(Rec."Line No.") + ' save');
                        CurrPage.SaveRecord();
                    end;
                }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
                        CurrPage.SaveRecord();
                    end;
                }
                field(Qty2; Rec.Qty2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
                        CurrPage.Update(true);
                    end;
                }
                field(Qty3; Rec.Qty3)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Entry('base', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new xline=' + Format(xRec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify qty=' + Format(Rec.Qty) + '/' + Format(Rec.Qty2) + '/' + Format(Rec.Qty3) + ' xqty=' + Format(xRec.Qty) + '/' + Format(xRec.Qty2) + '/' + Format(xRec.Qty3) + ' xline=' + Format(xRec."Line No."));
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        Log.Add('delete');
    end;
}

pageextension 79029 "PXE New Modify Lines Ext" extends "PXE New Modify Lines"
{
    layout
    {
        modify(Qty)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty', Rec.Qty, xRec.Qty, Rec, xRec);
            end;
        }
        modify(Qty2)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty2', Rec.Qty2, xRec.Qty2, Rec, xRec);
            end;
        }
        modify(Qty3)
        {
            trigger OnBeforeValidate()
            begin
                Log.Entry('before', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;

            trigger OnAfterValidate()
            begin
                Log.Entry('after', 'Qty3', Rec.Qty3, xRec.Qty3, Rec, xRec);
            end;
        }
    }

    var
        Log: Codeunit "PXT Log";
}

page 79030 "PXE Eight Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXE Eight Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 79031 "PXE Eight Trig Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXE Eight Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnOpenPage()
    begin
        Log.Add('host open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('host agr ' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('host agcr ' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('host new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('host insert ' + Rec."No.");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('host modify ' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('host query close');
        exit(true);
    end;
}

page 79032 "PXE Eight Ext Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXE Eight Ext Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 79033 "PXE Eight Ext Trig Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXE Eight Ext Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "PXT Log";

    trigger OnOpenPage()
    begin
        Log.Add('host open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('host agr ' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('host agcr ' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('host new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('host insert ' + Rec."No.");
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('host modify ' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('host query close');
        exit(true);
    end;
}

page 79034 "PXE Open Find Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXE Open Find Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 79035 "PXE New Modify Doc"
{
    PageType = Document;
    SourceTable = "LT Y41 GK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "PXE New Modify Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

codeunit 76737 "PXT Part Triggers Save Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PXT Log";

    // Document H1 has the lines 10000 and 20000 (quantities 1 and 2).
    local procedure Seed()
    var
        Head: Record "LT Y41 GK Row";
        Line: Record "PXT Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        AddLine(10000, 1);
        AddLine(20000, 2);
        Log.Take();
    end;

    local procedure AddLine(LineNo: Integer; Value: Integer)
    var
        Line: Record "PXT Line";
    begin
        Line."Doc No." := 'H1';
        Line."Line No." := LineNo;
        Line.Qty := Value;
        Line.Qty2 := Value;
        Line.Qty3 := Value;
        Line.Insert();
    end;

    local procedure Stored(): Text
    var
        Line: Record "PXT Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Doc No." + '/' + Format(Line."Line No.") + ': ' + Line."No." + ' ' + Line.Ref + ' ' + Format(Line.Qty) + ' ' + Format(Line.Qty2) + ' ' + Format(Line.Qty3) + '; ';
            until Line.Next() = 0;
        if Result = '' then
            exit('no lines');
        exit(Result);
    end;

    local procedure SetFirst(var Doc: TestPage "PXT Doc"; WithSave: Boolean)
    begin
        if WithSave then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
    end;

    local procedure SetQty(var Doc: TestPage "PXT Doc"; QtyIndex: Integer; NewValue: Integer)
    begin
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(NewValue);
            2:
                Doc.Lines.Qty2.SetValue(NewValue);
            3:
                Doc.Lines.Qty3.SetValue(NewValue);
        end;
    end;

    // The report's shape: the host opened with OpenNew, a header typed, then on the part's new line "No." (or Ref) and a quantity.
    local procedure HostOpenNew(var Observer: Codeunit "Probe Observer"; WithSave: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXT Doc";
    begin
        Seed();
        Doc.OpenNew();
        Doc."No.".SetValue('N1');
        Observer.Observe('header typed', Log.Take());
        SetFirst(Doc, WithSave);
        Observer.Observe('first field', Log.Take());
        Observer.Observe('lines after the first field', Stored());
        SetQty(Doc, QtyIndex, 5);
        Observer.Observe('quantity 0 -> 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        SetQty(Doc, QtyIndex, 6);
        Observer.Observe('quantity 5 -> 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure NewLineBelowStored(var Observer: Codeunit "Probe Observer"; WithSave: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXT Doc";
    begin
        Seed();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.Last();
        Doc.Lines.New();
        Log.Take();
        SetFirst(Doc, WithSave);
        Observer.Observe('first field', Log.Take());
        SetQty(Doc, QtyIndex, 5);
        Observer.Observe('quantity 0 -> 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure StoredLine(var Observer: Codeunit "Probe Observer"; WithSave: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXT Doc";
    begin
        Seed();
        Doc.OpenEdit();
        Doc.GoToKey('H1');
        Doc.Lines.First();
        Log.Take();
        SetFirst(Doc, WithSave);
        Observer.Observe('first field', Log.Take());
        SetQty(Doc, QtyIndex, 5);
        Observer.Observe('quantity 1 -> 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    [Test]
    procedure OpenNew_ItemNoSaves_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HostOpenNew(Observer, true, 1);
        Observer.Expect('header typed', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('first field', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; after No. line=0 save; ');
        Observer.Expect('lines after the first field', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 0 0; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty rec=5 xrec=0 xline=10000 line=10000; base Qty rec=5 xrec=0 xline=10000 line=10000; after Qty rec=5 xrec=0 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 -> 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_ItemNoSaves_Qty2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HostOpenNew(Observer, true, 2);
        Observer.Expect('header typed', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('first field', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; after No. line=0 save; ');
        Observer.Expect('lines after the first field', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 0 0; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty2 rec=5 xrec=0 xline=10000 line=10000; base Qty2 rec=5 xrec=0 xline=10000 line=10000; after Qty2 rec=5 xrec=0 xline=10000 line=10000; agr line=10000; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 5 0; ');
        Observer.Expect('quantity 5 -> 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; agr line=10000; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_ItemNoSaves_Qty3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HostOpenNew(Observer, true, 3);
        Observer.Expect('header typed', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('first field', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; after No. line=0 save; ');
        Observer.Expect('lines after the first field', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 0 0; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty3 rec=5 xrec=0 xline=10000 line=10000; base Qty3 rec=5 xrec=0 xline=10000 line=10000; after Qty3 rec=5 xrec=0 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 0 0; ');
        Observer.Expect('quantity 5 -> 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; after Qty3 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_Ref_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HostOpenNew(Observer, false, 1);
        Observer.Expect('header typed', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('first field', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('lines after the first field', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 -> 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_Ref_Qty3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        HostOpenNew(Observer, false, 3);
        Observer.Expect('header typed', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('first field', 'new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('lines after the first field', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 -> 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NewLine_ItemNoSaves_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewLineBelowStored(Observer, true, 1);
        Observer.Expect('first field', 'after No. line=0 save; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty rec=5 xrec=0 xline=30000 line=30000; base Qty rec=5 xrec=0 xline=30000 line=30000; after Qty rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NewLine_Ref_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewLineBelowStored(Observer, false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity 0 -> 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NewLine_ItemNoSaves_Qty3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        NewLineBelowStored(Observer, true, 3);
        Observer.Expect('first field', 'after No. line=0 save; ');
        Observer.Expect('quantity 0 -> 5', 'before Qty3 rec=5 xrec=0 xline=30000 line=30000; base Qty3 rec=5 xrec=0 xline=30000 line=30000; after Qty3 rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  0 0 0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  0 0 5; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_StoredLine_ItemNoSaves_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StoredLine(Observer, true, 1);
        Observer.Expect('first field', 'after No. line=10000 save; ');
        Observer.Expect('quantity 1 -> 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000: ITEM1  5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('lines after close', 'H1/10000: ITEM1  5 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_StoredLine_Ref_Qty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StoredLine(Observer, false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity 1 -> 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    local procedure WalkEightQuietHost(var Observer: Codeunit "Probe Observer"; Start: Text; NoFirst: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXE Eight Doc";
    begin
        Seed();
        case Start of
            'NewDoc':
                begin
                    Doc.OpenNew();
                    Doc."No.".SetValue('N1');
                end;
            'NewLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.Last();
                    Doc.Lines.New();
                end;
            'StoredLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.First();
                end;
        end;
        Log.Take();
        if NoFirst then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
        Observer.Observe('first field', Log.Take());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(5);
            2:
                Doc.Lines.Qty2.SetValue(5);
            3:
                Doc.Lines.Qty3.SetValue(5);
        end;
        Observer.Observe('quantity to 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(6);
            2:
                Doc.Lines.Qty2.SetValue(6);
            3:
                Doc.Lines.Qty3.SetValue(6);
        end;
        Observer.Observe('quantity 5 to 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure WalkEightTriggerHost(var Observer: Codeunit "Probe Observer"; Start: Text; NoFirst: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXE Eight Trig Doc";
    begin
        Seed();
        case Start of
            'NewDoc':
                begin
                    Doc.OpenNew();
                    Doc."No.".SetValue('N1');
                end;
            'NewLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.Last();
                    Doc.Lines.New();
                end;
            'StoredLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.First();
                end;
        end;
        Log.Take();
        if NoFirst then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
        Observer.Observe('first field', Log.Take());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(5);
            2:
                Doc.Lines.Qty2.SetValue(5);
            3:
                Doc.Lines.Qty3.SetValue(5);
        end;
        Observer.Observe('quantity to 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(6);
            2:
                Doc.Lines.Qty2.SetValue(6);
            3:
                Doc.Lines.Qty3.SetValue(6);
        end;
        Observer.Observe('quantity 5 to 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure WalkEightExtQuietHost(var Observer: Codeunit "Probe Observer"; Start: Text; NoFirst: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXE Eight Ext Doc";
    begin
        Seed();
        case Start of
            'NewDoc':
                begin
                    Doc.OpenNew();
                    Doc."No.".SetValue('N1');
                end;
            'NewLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.Last();
                    Doc.Lines.New();
                end;
            'StoredLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.First();
                end;
        end;
        Log.Take();
        if NoFirst then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
        Observer.Observe('first field', Log.Take());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(5);
            2:
                Doc.Lines.Qty2.SetValue(5);
            3:
                Doc.Lines.Qty3.SetValue(5);
        end;
        Observer.Observe('quantity to 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(6);
            2:
                Doc.Lines.Qty2.SetValue(6);
            3:
                Doc.Lines.Qty3.SetValue(6);
        end;
        Observer.Observe('quantity 5 to 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure WalkEightExtTriggerHost(var Observer: Codeunit "Probe Observer"; Start: Text; NoFirst: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXE Eight Ext Trig Doc";
    begin
        Seed();
        case Start of
            'NewDoc':
                begin
                    Doc.OpenNew();
                    Doc."No.".SetValue('N1');
                end;
            'NewLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.Last();
                    Doc.Lines.New();
                end;
            'StoredLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.First();
                end;
        end;
        Log.Take();
        if NoFirst then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
        Observer.Observe('first field', Log.Take());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(5);
            2:
                Doc.Lines.Qty2.SetValue(5);
            3:
                Doc.Lines.Qty3.SetValue(5);
        end;
        Observer.Observe('quantity to 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(6);
            2:
                Doc.Lines.Qty2.SetValue(6);
            3:
                Doc.Lines.Qty3.SetValue(6);
        end;
        Observer.Observe('quantity 5 to 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure WalkOpenFindQuietHost(var Observer: Codeunit "Probe Observer"; Start: Text; NoFirst: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXE Open Find Doc";
    begin
        Seed();
        case Start of
            'NewDoc':
                begin
                    Doc.OpenNew();
                    Doc."No.".SetValue('N1');
                end;
            'NewLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.Last();
                    Doc.Lines.New();
                end;
            'StoredLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.First();
                end;
        end;
        Log.Take();
        if NoFirst then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
        Observer.Observe('first field', Log.Take());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(5);
            2:
                Doc.Lines.Qty2.SetValue(5);
            3:
                Doc.Lines.Qty3.SetValue(5);
        end;
        Observer.Observe('quantity to 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(6);
            2:
                Doc.Lines.Qty2.SetValue(6);
            3:
                Doc.Lines.Qty3.SetValue(6);
        end;
        Observer.Observe('quantity 5 to 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    local procedure WalkNewModifyQuietHost(var Observer: Codeunit "Probe Observer"; Start: Text; NoFirst: Boolean; QtyIndex: Integer)
    var
        Doc: TestPage "PXE New Modify Doc";
    begin
        Seed();
        case Start of
            'NewDoc':
                begin
                    Doc.OpenNew();
                    Doc."No.".SetValue('N1');
                end;
            'NewLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.Last();
                    Doc.Lines.New();
                end;
            'StoredLine':
                begin
                    Doc.OpenEdit();
                    Doc.GoToKey('H1');
                    Doc.Lines.First();
                end;
        end;
        Log.Take();
        if NoFirst then
            Doc.Lines."No.".SetValue('ITEM1')
        else
            Doc.Lines.Ref.SetValue('REF1');
        Observer.Observe('first field', Log.Take());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(5);
            2:
                Doc.Lines.Qty2.SetValue(5);
            3:
                Doc.Lines.Qty3.SetValue(5);
        end;
        Observer.Observe('quantity to 5', Log.Take());
        Observer.Observe('lines after the quantity', Stored());
        case QtyIndex of
            1:
                Doc.Lines.Qty.SetValue(6);
            2:
                Doc.Lines.Qty2.SetValue(6);
            3:
                Doc.Lines.Qty3.SetValue(6);
        end;
        Observer.Observe('quantity 5 to 6', Log.Take());
        Doc.Close();
        Observer.Observe('lines after close', Stored());
    end;

    [Test]
    procedure Eight_QuietHost_NewDoc_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewDoc', false, 1);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewDoc_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewDoc', false, 2);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=10000; find =>; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=0/6/0 xqty=0/5/0 xline=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewDoc_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewDoc', false, 3);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; after Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=30000; find =>; agr line=30000; agr line=20000; agr line=10000; agr line=30000; find =; agr line=30000; agcr line=30000 xline=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=30000 line=30000; base Qty2 rec=6 xrec=5 xline=30000 line=30000; modify qty=0/6/0 xqty=0/5/0 xline=30000; after Qty2 rec=6 xrec=5 xline=30000 line=30000; find =>; agr line=30000; agr line=20000; agr line=10000; agr line=30000; find =; agr line=30000; agcr line=30000 xline=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_StoredLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'StoredLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; modify qty=5/1/1 xqty=1/1/1 xline=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/1/1 xqty=5/1/1 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 6 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_StoredLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'StoredLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=1 xline=10000 line=10000; base Qty2 rec=5 xrec=1 xline=10000 line=10000; modify qty=1/5/1 xqty=1/1/1 xline=10000; after Qty2 rec=5 xrec=1 xline=10000 line=10000; find =>; agr line=10000; agr line=20000; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 1 5 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=1/6/1 xqty=1/5/1 xline=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; agr line=10000; agr line=20000; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 6 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_StoredLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'StoredLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=1 xline=10000 line=10000; base Qty3 rec=5 xrec=1 xline=10000 line=10000; after Qty3 rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; after Qty3 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 1 6; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewDoc_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewDoc', true, 1);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=10000 line=10000; base Qty rec=5 xrec=0 xline=10000 line=10000; modify qty=5/0/0 xqty=0/0/0 xline=10000; after Qty rec=5 xrec=0 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_QuietHost_NewLine_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 30000, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightQuietHost(Observer, 'NewLine', true, 1);
        Observer.Expect('first field', 'base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=30000 line=30000; base Qty rec=5 xrec=0 xline=30000 line=30000; modify qty=5/0/0 xqty=0/0/0 xline=30000; after Qty rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; after Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewDoc_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewDoc', false, 1);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewDoc_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewDoc', false, 2);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=10000; find =>; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=0/6/0 xqty=0/5/0 xline=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewDoc_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewDoc', false, 3);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; after Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=30000; find =>; agr line=30000; agr line=20000; agr line=10000; agr line=30000; find =; agr line=30000; agcr line=30000 xline=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=30000 line=30000; base Qty2 rec=6 xrec=5 xline=30000 line=30000; modify qty=0/6/0 xqty=0/5/0 xline=30000; after Qty2 rec=6 xrec=5 xline=30000 line=30000; find =>; agr line=30000; agr line=20000; agr line=10000; agr line=30000; find =; agr line=30000; agcr line=30000 xline=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_StoredLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'StoredLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; modify qty=5/1/1 xqty=1/1/1 xline=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/1/1 xqty=5/1/1 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 6 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_StoredLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'StoredLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=1 xline=10000 line=10000; base Qty2 rec=5 xrec=1 xline=10000 line=10000; modify qty=1/5/1 xqty=1/1/1 xline=10000; after Qty2 rec=5 xrec=1 xline=10000 line=10000; find =>; agr line=10000; agr line=20000; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 1 5 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=1/6/1 xqty=1/5/1 xline=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; agr line=10000; agr line=20000; agr line=10000; find =; agr line=10000; agcr line=10000 xline=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 6 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_StoredLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'StoredLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=1 xline=10000 line=10000; base Qty3 rec=5 xrec=1 xline=10000 line=10000; after Qty3 rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; after Qty3 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 1 6; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewDoc_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewDoc', true, 1);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; new xline=0; agcr line=0 xline=0; base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=10000 line=10000; base Qty rec=5 xrec=0 xline=10000 line=10000; modify qty=5/0/0 xqty=0/0/0 xline=10000; after Qty rec=5 xrec=0 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Eight_TriggerHost_NewLine_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 30000, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightTriggerHost(Observer, 'NewLine', true, 1);
        Observer.Expect('first field', 'base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=30000 line=30000; base Qty rec=5 xrec=0 xline=30000 line=30000; modify qty=5/0/0 xqty=0/0/0 xline=30000; after Qty rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; after Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewDoc_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewDoc', false, 1);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; totals Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; totals Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewDoc_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewDoc', false, 2);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; ');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; totals Qty2 rec=5 xrec=0 xline=0 line=10000; find =>; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=0/6/0 xqty=0/5/0 xline=10000; totals Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewDoc_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewDoc', false, 3);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; ');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; totals Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; totals Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; totals Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; totals Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; totals Qty2 rec=5 xrec=0 xline=0 line=30000; find =>; agr line=30000; ext agr line=30000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; agr line=30000; ext agr line=30000; find =; agr line=30000; ext agr line=30000; agcr line=30000 xline=30000; ext agcr line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=30000 line=30000; base Qty2 rec=6 xrec=5 xline=30000 line=30000; modify qty=0/6/0 xqty=0/5/0 xline=30000; totals Qty2 rec=6 xrec=5 xline=30000 line=30000; find =>; agr line=30000; ext agr line=30000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; agr line=30000; ext agr line=30000; find =; agr line=30000; ext agr line=30000; agcr line=30000 xline=30000; ext agcr line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; totals Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; totals Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_StoredLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 (the page procedure logs the sum with the two other quantities: 3) and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'StoredLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; modify qty=5/1/1 xqty=1/1/1 xline=10000; totals Qty rec=7 xrec=3 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/1/1 xqty=5/1/1 xline=10000; totals Qty rec=8 xrec=7 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 6 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_StoredLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 (the page procedure logs the sum with the two other quantities: 3) and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'StoredLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=1 xline=10000 line=10000; base Qty2 rec=5 xrec=1 xline=10000 line=10000; modify qty=1/5/1 xqty=1/1/1 xline=10000; totals Qty2 rec=7 xrec=3 xline=10000 line=10000; find =>; agr line=10000; ext agr line=10000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 1 5 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=1/6/1 xqty=1/5/1 xline=10000; totals Qty2 rec=8 xrec=7 xline=10000 line=10000; find =>; agr line=10000; ext agr line=10000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 6 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_StoredLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 (the page procedure logs the sum with the two other quantities: 3) and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'StoredLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=1 xline=10000 line=10000; base Qty3 rec=5 xrec=1 xline=10000 line=10000; totals Qty3 rec=7 xrec=3 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; totals Qty3 rec=8 xrec=7 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 1 6; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewDoc_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewDoc', true, 1);
        Observer.Expect('first field', 'find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=10000 line=10000; base Qty rec=5 xrec=0 xline=10000 line=10000; modify qty=5/0/0 xqty=0/0/0 xline=10000; totals Qty rec=5 xrec=0 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; totals Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_QuietHost_NewLine_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 30000, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtQuietHost(Observer, 'NewLine', true, 1);
        Observer.Expect('first field', 'base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=30000 line=30000; base Qty rec=5 xrec=0 xline=30000 line=30000; modify qty=5/0/0 xqty=0/0/0 xline=30000; totals Qty rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; totals Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewDoc_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewDoc', false, 1);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; totals Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; totals Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewDoc_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewDoc', false, 2);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; ');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; totals Qty2 rec=5 xrec=0 xline=0 line=10000; find =>; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=0/6/0 xqty=0/5/0 xline=10000; totals Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewDoc_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewDoc', false, 3);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; ');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; totals Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; totals Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; totals Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; totals Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; totals Qty2 rec=5 xrec=0 xline=0 line=30000; find =>; agr line=30000; ext agr line=30000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; agr line=30000; ext agr line=30000; find =; agr line=30000; ext agr line=30000; agcr line=30000 xline=30000; ext agcr line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=30000 line=30000; base Qty2 rec=6 xrec=5 xline=30000 line=30000; modify qty=0/6/0 xqty=0/5/0 xline=30000; totals Qty2 rec=6 xrec=5 xline=30000 line=30000; find =>; agr line=30000; ext agr line=30000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; agr line=30000; ext agr line=30000; find =; agr line=30000; ext agr line=30000; agcr line=30000 xline=30000; ext agcr line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; totals Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; totals Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_StoredLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 (the page procedure logs the sum with the two other quantities: 3) and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'StoredLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; modify qty=5/1/1 xqty=1/1/1 xline=10000; totals Qty rec=7 xrec=3 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/1/1 xqty=5/1/1 xline=10000; totals Qty rec=8 xrec=7 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 6 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_StoredLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 (the page procedure logs the sum with the two other quantities: 3) and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'StoredLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=1 xline=10000 line=10000; base Qty2 rec=5 xrec=1 xline=10000 line=10000; modify qty=1/5/1 xqty=1/1/1 xline=10000; totals Qty2 rec=7 xrec=3 xline=10000 line=10000; find =>; agr line=10000; ext agr line=10000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 1 5 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=1/6/1 xqty=1/5/1 xline=10000; totals Qty2 rec=8 xrec=7 xline=10000 line=10000; find =>; agr line=10000; ext agr line=10000; agr line=20000; ext agr line=20000; agr line=10000; ext agr line=10000; find =; agr line=10000; ext agr line=10000; agcr line=10000 xline=10000; ext agcr line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 6 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_StoredLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 (the page procedure logs the sum with the two other quantities: 3) and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'StoredLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=1 xline=10000 line=10000; base Qty3 rec=5 xrec=1 xline=10000 line=10000; totals Qty3 rec=7 xrec=3 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; totals Qty3 rec=8 xrec=7 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 1 6; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewDoc_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewDoc', true, 1);
        Observer.Expect('first field', 'host insert N1; find =><; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; new xline=0; agcr line=0 xline=0; ext agcr line=0; base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=10000 line=10000; base Qty rec=5 xrec=0 xline=10000 line=10000; modify qty=5/0/0 xqty=0/0/0 xline=10000; totals Qty rec=5 xrec=0 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; totals Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure EightExt_TriggerHost_NewLine_NoFirst_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 30000, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkEightExtTriggerHost(Observer, 'NewLine', true, 1);
        Observer.Expect('first field', 'base No. line=0 save; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=30000 line=30000; base Qty rec=5 xrec=0 xline=30000 line=30000; modify qty=5/0/0 xqty=0/0/0 xline=30000; totals Qty rec=5 xrec=0 xline=30000 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; totals Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000: ITEM1  6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_NewDoc_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'NewDoc', false, 1);
        Observer.Expect('first field', 'find =><; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_NewDoc_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'NewDoc', false, 2);
        Observer.Expect('first field', 'find =><; ');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=10000; find =>; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_NewDoc_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'NewDoc', false, 3);
        Observer.Expect('first field', 'find =><; ');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_NewLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'NewLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; after Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_NewLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'NewLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=30000; find =>; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=30000 line=30000; base Qty2 rec=6 xrec=5 xline=30000 line=30000; after Qty2 rec=6 xrec=5 xline=30000 line=30000; find =>; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_NewLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'NewLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_StoredLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'StoredLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 6 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_StoredLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'StoredLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=1 xline=10000 line=10000; base Qty2 rec=5 xrec=1 xline=10000 line=10000; after Qty2 rec=5 xrec=1 xline=10000 line=10000; find =>; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 1 5 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; find =>; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 6 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure OpenFind_QuietHost_StoredLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkOpenFindQuietHost(Observer, 'StoredLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=1 xline=10000 line=10000; base Qty3 rec=5 xrec=1 xline=10000 line=10000; after Qty3 rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; after Qty3 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 1 6; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_NewDoc_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'NewDoc', false, 1);
        Observer.Expect('first field', 'new xline=0; new xline=0; new xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/0/0 xqty=5/0/0 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_NewDoc_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'NewDoc', false, 2);
        Observer.Expect('first field', 'new xline=0; new xline=0; new xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=0/6/0 xqty=0/5/0 xline=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_NewDoc_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'NewDoc', false, 3);
        Observer.Expect('first field', 'new xline=0; new xline=0; new xline=0; ');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; N1/10000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_NewLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'NewLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=0 xline=0 line=0; base Qty rec=5 xrec=0 xline=0 line=0; after Qty rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 5 0 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=30000 line=30000; base Qty rec=6 xrec=5 xline=30000 line=30000; modify qty=6/0/0 xqty=5/0/0 xline=30000; after Qty rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 6 0 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_NewLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 30000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'NewLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=0 xline=0 line=0; base Qty2 rec=5 xrec=0 xline=0 line=0; after Qty2 rec=5 xrec=0 xline=0 line=30000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 5 0; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=30000 line=30000; base Qty2 rec=6 xrec=5 xline=30000 line=30000; modify qty=0/6/0 xqty=0/5/0 xline=30000; after Qty2 rec=6 xrec=5 xline=30000 line=30000; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 6 0; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_NewLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 0 and Line No. 0, Rec has Line No. 0.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'NewLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=0 xline=0 line=0; base Qty3 rec=5 xrec=0 xline=0 line=0; after Qty3 rec=5 xrec=0 xline=0 line=0; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=0 line=0; base Qty3 rec=6 xrec=5 xline=0 line=0; after Qty3 rec=6 xrec=5 xline=0 line=0; ');
        Observer.Expect('lines after close', 'H1/10000:   1 1 1; H1/20000:   2 2 2; H1/30000:  REF1 0 0 6; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_StoredLine_SaveRecord_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'StoredLine', false, 1);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty rec=5 xrec=1 xline=10000 line=10000; base Qty rec=5 xrec=1 xline=10000 line=10000; modify qty=5/1/1 xqty=1/1/1 xline=10000; after Qty rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 5 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty rec=6 xrec=5 xline=10000 line=10000; base Qty rec=6 xrec=5 xline=10000 line=10000; modify qty=6/1/1 xqty=5/1/1 xline=10000; after Qty rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 6 1 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_StoredLine_UpdateTrue_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'StoredLine', false, 2);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty2 rec=5 xrec=1 xline=10000 line=10000; base Qty2 rec=5 xrec=1 xline=10000 line=10000; modify qty=1/5/1 xqty=1/1/1 xline=10000; after Qty2 rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:  REF1 1 5 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty2 rec=6 xrec=5 xline=10000 line=10000; base Qty2 rec=6 xrec=5 xline=10000 line=10000; modify qty=1/6/1 xqty=1/5/1 xline=10000; after Qty2 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 6 1; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;

    [Test]
    procedure NewModify_QuietHost_StoredLine_NoCall_ExtSeesBaseXRec()
    // CLAIM: OnAfterValidate of the page extension reads the same xRec as OnValidate of the control. First quantity: xRec has 1 and Line No. 10000, Rec has Line No. 10000.
    var
        Observer: Codeunit "Probe Observer";
    begin
        WalkNewModifyQuietHost(Observer, 'StoredLine', false, 3);
        Observer.Expect('first field', '');
        Observer.Expect('quantity to 5', 'before Qty3 rec=5 xrec=1 xline=10000 line=10000; base Qty3 rec=5 xrec=1 xline=10000 line=10000; after Qty3 rec=5 xrec=1 xline=10000 line=10000; ');
        Observer.Expect('lines after the quantity', 'H1/10000:   1 1 1; H1/20000:   2 2 2; ');
        Observer.Expect('quantity 5 to 6', 'before Qty3 rec=6 xrec=5 xline=10000 line=10000; base Qty3 rec=6 xrec=5 xline=10000 line=10000; after Qty3 rec=6 xrec=5 xline=10000 line=10000; ');
        Observer.Expect('lines after close', 'H1/10000:  REF1 1 1 6; H1/20000:   2 2 2; ');
        Observer.Verify();
    end;
}
