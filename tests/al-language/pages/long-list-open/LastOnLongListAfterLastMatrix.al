// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope (Cloud). TestPage; ModalPageHandler and PageHandler with a TestPage.
// local object: the call or table write between TestPage.Last() and the next step, the page shape and the route decide the read log of the step
// singleinstance-shared-on-purpose: the test codeunits of the LastOnLongListSteps* files open the pages of this file, which write LAL Log;
//   each of their tests empties the log with Take() after it opens the page and reads only what its own calls added.
// Fixtures used: Probe Observer (codeunit 69160); own table 53687, log codeunit 53641, part page 53642, list pages 53643 to 53653 and 53688, test codeunit 53655
// Probe (al-runtime-rs issue 6924): neighbor of LastOnLongListGoToAfterLast.al. Each test opens a list of 20 to 41
//   rows, calls Last() (s1), then the chain in the test name (s2, s3). Chain: L Last, P Previous, F First, N Next, E Editable, Gk3/Gk5/Gk7 GoToKey,
//   Gr5 GoToRecord(row 5), Ff5 FindFirstField(Id,'5'), Ins/ModN/DelN/Del7 a table write by the test, GkNew/GkN GoToKey(N+100)/(N).
//   Groups: Call, Write (25 and 41 rows, pages with and without a function column), Shape (part, find page, no OnAfterGetCurrRecord, no trigger,
//   editable list with OpenView and OpenEdit), Route (lookup variable, Page.RunModal, Page.Run), Rows20.
//   Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, F column function, P/Q part triggers, F(..)/N(..) find triggers; entry count in front.
// Result (28.5 and 29.0 equal; 27.5 equal in one measured run, not repeated): see the Expect lines. GoToKey and GoToRecord after Last() read rows 1 to 5
//   after any call between (after First rows 2 to 5); a second Last() reads nothing after Last, Next (No), Editable, a failed FindFirstField (FindFirstField(Id,'5') answers No after Last(); the cause is not measured), and
//   only the last row after Previous, First or GoToKey; a table write between changes none of this; GoToKey(N) after a modify shows the new name.
//   The log of a GoToKey to a deleted key (tests ..._LDelNGkN and ..._LDel7Gk7, 8 tests) is asserted per version: BC 27.5 and 29.0 equal, BC 28.5 shorter
//   (stable over 4 runs; for example 173 entries on 27.5 and 29.0, 148 on 28.5 for 25 rows on the page without a function column), so the expectation is keyed on BC 28.
// Not measured: row counts above 41, filtered or descending views, steps after the GoToKey step.
// CLAIM: After Last(), GoToKey and GoToRecord read rows 1 to 5 whatever call came between (rows 2 to 5 after First); a second Last() reads nothing after Last, Next, Editable or a failed FindFirstField and only the last row after Previous, First or GoToKey; a table write between changes none of this.
// BC versions: 27, 28, 29

table 53687 "LAL Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 53641 "LAL Log"
{
    SingleInstance = true;
    var
        Text: Text;
        Entries: Integer;

    procedure Add(Entry: Text)
    begin
        if Text <> '' then
            Text += ';';
        Text += Entry;
        Entries += 1;
    end;

    procedure Take() Result: Text
    begin
        Result := Format(Entries) + ':' + Text;
        Text := '';
        Entries := 0;
    end;
}

page 53642 "LAL Card Part"
{
    PageType = CardPart;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('P' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Q' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53643 "LAL Base Fn"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53644 "LAL Base Pl"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53645 "LAL Part Fn"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Sub; "LAL Card Part") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53646 "LAL Part Pl"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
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
            part(Sub; "LAL Card Part") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53647 "LAL Find Fn"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53648 "LAL Find Pl"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53649 "LAL NoCurr Fn"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53650 "LAL NoCurr Pl"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53651 "LAL NoTrig Fn"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53652 "LAL NoTrig Pl"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    var
        Log: Codeunit "LAL Log";
}

page 53653 "LAL Edit Fn"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

page 53688 "LAL Edit Pl"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

codeunit 53655 "LAL After Last Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LAL Log";
        Script: Text;
        Rows: Integer;

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LAL Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        Rows := Count;
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    local procedure WriteOp(Op: Text): Boolean
    var
        Row: Record "LAL Row";
    begin
        case Op of
            'Ins':
                begin
                    Row.Init();
                    Row.Id := Rows + 100;
                    Row.Name := 'X';
                    Row.Insert();
                end;
            'ModN':
                begin
                    Row.Get(Rows);
                    Row.Name := 'M';
                    Row.Modify();
                end;
            'DelN':
                begin
                    Row.Get(Rows);
                    Row.Delete();
                end;
            'Del7':
                begin
                    Row.Get(7);
                    Row.Delete();
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure Snap_BaseFn(var P: TestPage "LAL Base Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_BaseFn(var P: TestPage "LAL Base Fn"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_BaseFn(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_BaseFn(P, Tag, Format(P.Last()));
                    'P': Snap_BaseFn(P, Tag, Format(P.Previous()));
                    'F': Snap_BaseFn(P, Tag, Format(P.First()));
                    'N': Snap_BaseFn(P, Tag, Format(P.Next()));
                    'E': Snap_BaseFn(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_BaseFn(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_BaseFn(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_BaseFn(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_BaseFn(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_BaseFn(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_BaseFn(var P: TestPage "LAL Base Fn")
    begin
        Ops_BaseFn(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_BaseFn(var P: TestPage "LAL Base Fn")
    begin
        Ops_BaseFn(P, Script);
    end;

    local procedure Snap_BasePl(var P: TestPage "LAL Base Pl"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_BasePl(var P: TestPage "LAL Base Pl"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_BasePl(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_BasePl(P, Tag, Format(P.Last()));
                    'P': Snap_BasePl(P, Tag, Format(P.Previous()));
                    'F': Snap_BasePl(P, Tag, Format(P.First()));
                    'N': Snap_BasePl(P, Tag, Format(P.Next()));
                    'E': Snap_BasePl(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_BasePl(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_BasePl(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_BasePl(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_BasePl(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_BasePl(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_BasePl(var P: TestPage "LAL Base Pl")
    begin
        Ops_BasePl(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_BasePl(var P: TestPage "LAL Base Pl")
    begin
        Ops_BasePl(P, Script);
    end;

    local procedure Snap_PartFn(var P: TestPage "LAL Part Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Part', P.Sub.Id.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_PartFn(var P: TestPage "LAL Part Fn"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_PartFn(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_PartFn(P, Tag, Format(P.Last()));
                    'P': Snap_PartFn(P, Tag, Format(P.Previous()));
                    'F': Snap_PartFn(P, Tag, Format(P.First()));
                    'N': Snap_PartFn(P, Tag, Format(P.Next()));
                    'E': Snap_PartFn(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_PartFn(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_PartFn(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_PartFn(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_PartFn(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_PartFn(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_PartFn(var P: TestPage "LAL Part Fn")
    begin
        Ops_PartFn(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_PartFn(var P: TestPage "LAL Part Fn")
    begin
        Ops_PartFn(P, Script);
    end;

    local procedure Snap_PartPl(var P: TestPage "LAL Part Pl"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Part', P.Sub.Id.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_PartPl(var P: TestPage "LAL Part Pl"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_PartPl(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_PartPl(P, Tag, Format(P.Last()));
                    'P': Snap_PartPl(P, Tag, Format(P.Previous()));
                    'F': Snap_PartPl(P, Tag, Format(P.First()));
                    'N': Snap_PartPl(P, Tag, Format(P.Next()));
                    'E': Snap_PartPl(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_PartPl(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_PartPl(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_PartPl(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_PartPl(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_PartPl(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_PartPl(var P: TestPage "LAL Part Pl")
    begin
        Ops_PartPl(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_PartPl(var P: TestPage "LAL Part Pl")
    begin
        Ops_PartPl(P, Script);
    end;

    local procedure Snap_FindFn(var P: TestPage "LAL Find Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_FindFn(var P: TestPage "LAL Find Fn"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_FindFn(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_FindFn(P, Tag, Format(P.Last()));
                    'P': Snap_FindFn(P, Tag, Format(P.Previous()));
                    'F': Snap_FindFn(P, Tag, Format(P.First()));
                    'N': Snap_FindFn(P, Tag, Format(P.Next()));
                    'E': Snap_FindFn(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_FindFn(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_FindFn(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_FindFn(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_FindFn(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_FindFn(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_FindFn(var P: TestPage "LAL Find Fn")
    begin
        Ops_FindFn(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_FindFn(var P: TestPage "LAL Find Fn")
    begin
        Ops_FindFn(P, Script);
    end;

    local procedure Snap_FindPl(var P: TestPage "LAL Find Pl"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_FindPl(var P: TestPage "LAL Find Pl"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_FindPl(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_FindPl(P, Tag, Format(P.Last()));
                    'P': Snap_FindPl(P, Tag, Format(P.Previous()));
                    'F': Snap_FindPl(P, Tag, Format(P.First()));
                    'N': Snap_FindPl(P, Tag, Format(P.Next()));
                    'E': Snap_FindPl(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_FindPl(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_FindPl(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_FindPl(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_FindPl(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_FindPl(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_FindPl(var P: TestPage "LAL Find Pl")
    begin
        Ops_FindPl(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_FindPl(var P: TestPage "LAL Find Pl")
    begin
        Ops_FindPl(P, Script);
    end;

    local procedure Snap_NoCurrFn(var P: TestPage "LAL NoCurr Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_NoCurrFn(var P: TestPage "LAL NoCurr Fn"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_NoCurrFn(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_NoCurrFn(P, Tag, Format(P.Last()));
                    'P': Snap_NoCurrFn(P, Tag, Format(P.Previous()));
                    'F': Snap_NoCurrFn(P, Tag, Format(P.First()));
                    'N': Snap_NoCurrFn(P, Tag, Format(P.Next()));
                    'E': Snap_NoCurrFn(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_NoCurrFn(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_NoCurrFn(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_NoCurrFn(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_NoCurrFn(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_NoCurrFn(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_NoCurrFn(var P: TestPage "LAL NoCurr Fn")
    begin
        Ops_NoCurrFn(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_NoCurrFn(var P: TestPage "LAL NoCurr Fn")
    begin
        Ops_NoCurrFn(P, Script);
    end;

    local procedure Snap_NoCurrPl(var P: TestPage "LAL NoCurr Pl"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_NoCurrPl(var P: TestPage "LAL NoCurr Pl"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_NoCurrPl(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_NoCurrPl(P, Tag, Format(P.Last()));
                    'P': Snap_NoCurrPl(P, Tag, Format(P.Previous()));
                    'F': Snap_NoCurrPl(P, Tag, Format(P.First()));
                    'N': Snap_NoCurrPl(P, Tag, Format(P.Next()));
                    'E': Snap_NoCurrPl(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_NoCurrPl(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_NoCurrPl(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_NoCurrPl(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_NoCurrPl(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_NoCurrPl(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_NoCurrPl(var P: TestPage "LAL NoCurr Pl")
    begin
        Ops_NoCurrPl(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_NoCurrPl(var P: TestPage "LAL NoCurr Pl")
    begin
        Ops_NoCurrPl(P, Script);
    end;

    local procedure Snap_NoTrigFn(var P: TestPage "LAL NoTrig Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_NoTrigFn(var P: TestPage "LAL NoTrig Fn"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_NoTrigFn(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_NoTrigFn(P, Tag, Format(P.Last()));
                    'P': Snap_NoTrigFn(P, Tag, Format(P.Previous()));
                    'F': Snap_NoTrigFn(P, Tag, Format(P.First()));
                    'N': Snap_NoTrigFn(P, Tag, Format(P.Next()));
                    'E': Snap_NoTrigFn(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_NoTrigFn(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_NoTrigFn(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_NoTrigFn(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_NoTrigFn(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_NoTrigFn(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_NoTrigFn(var P: TestPage "LAL NoTrig Fn")
    begin
        Ops_NoTrigFn(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_NoTrigFn(var P: TestPage "LAL NoTrig Fn")
    begin
        Ops_NoTrigFn(P, Script);
    end;

    local procedure Snap_NoTrigPl(var P: TestPage "LAL NoTrig Pl"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_NoTrigPl(var P: TestPage "LAL NoTrig Pl"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_NoTrigPl(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_NoTrigPl(P, Tag, Format(P.Last()));
                    'P': Snap_NoTrigPl(P, Tag, Format(P.Previous()));
                    'F': Snap_NoTrigPl(P, Tag, Format(P.First()));
                    'N': Snap_NoTrigPl(P, Tag, Format(P.Next()));
                    'E': Snap_NoTrigPl(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_NoTrigPl(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_NoTrigPl(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_NoTrigPl(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_NoTrigPl(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_NoTrigPl(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_NoTrigPl(var P: TestPage "LAL NoTrig Pl")
    begin
        Ops_NoTrigPl(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_NoTrigPl(var P: TestPage "LAL NoTrig Pl")
    begin
        Ops_NoTrigPl(P, Script);
    end;

    local procedure Snap_EditFn(var P: TestPage "LAL Edit Fn"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Col', P.CalcCol.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_EditFn(var P: TestPage "LAL Edit Fn"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_EditFn(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_EditFn(P, Tag, Format(P.Last()));
                    'P': Snap_EditFn(P, Tag, Format(P.Previous()));
                    'F': Snap_EditFn(P, Tag, Format(P.First()));
                    'N': Snap_EditFn(P, Tag, Format(P.Next()));
                    'E': Snap_EditFn(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_EditFn(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_EditFn(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_EditFn(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_EditFn(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_EditFn(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_EditFn(var P: TestPage "LAL Edit Fn")
    begin
        Ops_EditFn(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_EditFn(var P: TestPage "LAL Edit Fn")
    begin
        Ops_EditFn(P, Script);
    end;

    local procedure Snap_EditPl(var P: TestPage "LAL Edit Pl"; Tag: Text; Result: Text)
    begin
        Observer.Observe(Tag, Result);
        Observer.Observe(Tag + 'Row', P.Id.Value());
        Observer.Observe(Tag + 'Name', P.Name.Value());
        Observer.Observe(Tag + 'Log', Log.Take());
    end;

    local procedure Ops_EditPl(var P: TestPage "LAL Edit Pl"; Ops: Text)
    var
        Op: Text;
        Index: Integer;
        Tag: Text;
        Row: Record "LAL Row";
        N: Integer;
    begin
        Snap_EditPl(P, 'open', '');
        foreach Op in Ops.Split(',') do begin
            Index += 1;
            Tag := 's' + Format(Index);
            if WriteOp(Op) then begin
                Observer.Observe(Tag, Op);
                Observer.Observe(Tag + 'Log', Log.Take());
            end else
                case Op of
                    'L': Snap_EditPl(P, Tag, Format(P.Last()));
                    'P': Snap_EditPl(P, Tag, Format(P.Previous()));
                    'F': Snap_EditPl(P, Tag, Format(P.First()));
                    'N': Snap_EditPl(P, Tag, Format(P.Next()));
                    'E': Snap_EditPl(P, Tag, Format(P.Editable()));
                    'Ff5': Snap_EditPl(P, Tag, Format(P.FindFirstField(P.Id, '5')));
                    'GkNew': Snap_EditPl(P, Tag, Format(P.GoToKey(Rows + 100)));
                    'GkN': Snap_EditPl(P, Tag, Format(P.GoToKey(Rows)));
                    else begin
                        Evaluate(N, CopyStr(Op, 3));
                        if CopyStr(Op, 1, 2) = 'Gk' then
                            Snap_EditPl(P, Tag, Format(P.GoToKey(N)))
                        else begin
                            Row.Get(N);
                            Snap_EditPl(P, Tag, Format(P.GoToRecord(Row)));
                        end;
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure HModal_EditPl(var P: TestPage "LAL Edit Pl")
    begin
        Ops_EditPl(P, Script);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HRun_EditPl(var P: TestPage "LAL Edit Pl")
    begin
        Ops_EditPl(P, Script);
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LPGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,P,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '24');
        Observer.Expect('s2Name', 'N24');
        Observer.Expect('s2Col', 'v24');
        Observer.Expect('s2Log', '5:R24;R24;F24;C24;F24');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LPGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,P,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '24');
        Observer.Expect('s2Name', 'N24');
        Observer.Expect('s2Col', 'v24');
        Observer.Expect('s2Log', '5:R24;R24;F24;C24;F24');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LPL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,P,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '24');
        Observer.Expect('s2Name', 'N24');
        Observer.Expect('s2Col', 'v24');
        Observer.Expect('s2Log', '5:R24;R24;F24;C24;F24');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '5:R25;R25;F25;C25;F25');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LFGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,F,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Col', 'v1');
        Observer.Expect('s2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '20:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LFGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,F,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Col', 'v1');
        Observer.Expect('s2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '20:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LFL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,F,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Col', 'v1');
        Observer.Expect('s2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '5:R25;R25;F25;C25;F25');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LNGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,N,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LNGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,N,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LNL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,N,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LEGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,E,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LEGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,E,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LEL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,E,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LGk3Gk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk3,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Col', 'v3');
        Observer.Expect('s2Log', '15:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LGk3Gr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk3,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Col', 'v3');
        Observer.Expect('s2Log', '15:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LGk3L()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk3,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Col', 'v3');
        Observer.Expect('s2Log', '15:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '5:R25;R25;F25;C25;F25');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LFf5Gk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ff5,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '125:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LFf5Gr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ff5,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '125:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LFf5L()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ff5,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '125:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_25Rows_View_LL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LPGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,P,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '24');
        Observer.Expect('s2Name', 'N24');
        Observer.Expect('s2Log', '3:R24;R24;C24');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LPGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,P,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '24');
        Observer.Expect('s2Name', 'N24');
        Observer.Expect('s2Log', '3:R24;R24;C24');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LPL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,P,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '24');
        Observer.Expect('s2Name', 'N24');
        Observer.Expect('s2Log', '3:R24;R24;C24');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '3:R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LFGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,F,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Log', '3:R1;R1;C1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '12:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LFGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,F,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Log', '3:R1;R1;C1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '12:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LFL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,F,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Log', '3:R1;R1;C1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '3:R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LNGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,N,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LNGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,N,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LNL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,N,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LEGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,E,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LEGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,E,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LEL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,E,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LGk3Gk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk3,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Log', '9:R1;R1;C1;R2;R2;C2;R3;R3;C3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LGk3Gr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk3,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Log', '9:R1;R1;C1;R2;R2;C2;R3;R3;C3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LGk3L()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk3,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Log', '9:R1;R1;C1;R2;R2;C2;R3;R3;C3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '3:R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LFf5Gk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Ff5,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '75:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LFf5Gr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Ff5,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '75:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LFf5L()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Ff5,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '75:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_25Rows_View_LL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LPGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,P,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '40');
        Observer.Expect('s2Name', 'N40');
        Observer.Expect('s2Col', 'v40');
        Observer.Expect('s2Log', '5:R40;R40;F40;C40;F40');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LPGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,P,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '40');
        Observer.Expect('s2Name', 'N40');
        Observer.Expect('s2Col', 'v40');
        Observer.Expect('s2Log', '5:R40;R40;F40;C40;F40');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LPL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,P,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '40');
        Observer.Expect('s2Name', 'N40');
        Observer.Expect('s2Col', 'v40');
        Observer.Expect('s2Log', '5:R40;R40;F40;C40;F40');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '5:R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LFGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,F,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Col', 'v1');
        Observer.Expect('s2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '20:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LFGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,F,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Col', 'v1');
        Observer.Expect('s2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '20:R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LFL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,F,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Col', 'v1');
        Observer.Expect('s2Log', '5:R1;R1;F1;C1;F1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '5:R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LNGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,N,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LNGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,N,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LNL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,N,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LEGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,E,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LEGr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,E,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LEL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,E,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LGk3Gk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk3,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Col', 'v3');
        Observer.Expect('s2Log', '15:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LGk3Gr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk3,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Col', 'v3');
        Observer.Expect('s2Log', '15:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LGk3L()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk3,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Col', 'v3');
        Observer.Expect('s2Log', '15:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '5:R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LFf5Gk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ff5,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LFf5Gr5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ff5,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BaseFn_41Rows_View_LFf5L()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ff5,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LPGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,P,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '40');
        Observer.Expect('s2Name', 'N40');
        Observer.Expect('s2Log', '3:R40;R40;C40');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LPGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,P,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '40');
        Observer.Expect('s2Name', 'N40');
        Observer.Expect('s2Log', '3:R40;R40;C40');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LPL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,P,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '40');
        Observer.Expect('s2Name', 'N40');
        Observer.Expect('s2Log', '3:R40;R40;C40');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '3:R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LFGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,F,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Log', '3:R1;R1;C1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '12:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LFGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,F,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Log', '3:R1;R1;C1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '12:R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LFL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,F,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '1');
        Observer.Expect('s2Name', 'N1');
        Observer.Expect('s2Log', '3:R1;R1;C1');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '3:R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LNGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,N,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LNGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,N,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LNL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,N,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LEGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,E,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LEGr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,E,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LEL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,E,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LGk3Gk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk3,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Log', '9:R1;R1;C1;R2;R2;C2;R3;R3;C3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LGk3Gr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk3,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Log', '9:R1;R1;C1;R2;R2;C2;R3;R3;C3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LGk3L()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk3,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '3');
        Observer.Expect('s2Name', 'N3');
        Observer.Expect('s2Log', '9:R1;R1;C1;R2;R2;C2;R3;R3;C3');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '3:R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LFf5Gk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Ff5,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LFf5Gr5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Ff5,Gr5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Call_BasePl_41Rows_View_LFf5L()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Ff5,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'No');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LInsL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ins,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LInsGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ins,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LModNL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,ModN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LModNGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,ModN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LDelNL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,DelN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LDelNGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,DelN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LDel7L()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Del7,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LDel7Gk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Del7,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LInsL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Ins,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LInsGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Ins,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LModNL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,ModN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LModNGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,ModN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LDelNL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,DelN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LDelNGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,DelN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LDel7L()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Del7,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LDel7Gk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Del7,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LInsGkNew()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ins,GkNew');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '125:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LModNGkN()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,ModN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'M');
        Observer.Expect('s3Col', 'v25');
        Observer.Expect('s3Log', '125:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_25Rows_View_LDelNGkN()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,DelN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '24');
        Observer.Expect('s3Name', 'N24');
        Observer.Expect('s3Col', 'v24');
// BC 28.5 gives a shorter log than 27.5 and 29.0 for a GoToKey to a deleted key (header, Result); every guard in this file is that case.
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '248:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R24;F24;C24;F24;R24;F24;C24;F24;R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24');
#else
        Observer.Expect('s3Log', '297:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R24;F24;C24;F24;R24;F24;R23;F23;R22;F22;R21;F21;R20;F20;R19;F19;R18;F18;R17;F17;R16;F16;R15;F15;R14;F14;R13;F13;R12;F12;R11;F11;R10;F10;R9;F9;R8;F8;R7;F7;R6;F6;R5;F5;R4;F4;R24;R24;F24;C24;F24;R4;R3;F3;R2;F2;R1;F1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BaseFn_25Rows_View_LDel7Gk7()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BaseFn(P, 'L,Del7,Gk7');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Col', 'v25');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '128:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R6;F6;C6;F6;R6;F6;C6;F6;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
#else
        Observer.Expect('s3Log', '178:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R6;F6;C6;F6;R6;F6;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R6;R5;F5;R4;F4;R3;F3;R2;F2;R1;F1;R6;R6;F6;C6;F6;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BasePl_25Rows_View_LInsGkNew()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Ins,GkNew');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
        Observer.Expect('s3Log', '75:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LModNGkN()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,ModN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'M');
        Observer.Expect('s3Log', '75:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_25Rows_View_LDelNGkN()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,DelN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '24');
        Observer.Expect('s3Name', 'N24');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '148:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R24;C24;R24;C24;R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24');
#else
        Observer.Expect('s3Log', '173:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R24;C24;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R24;R24;C24;R4;R3;R2;R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BasePl_25Rows_View_LDel7Gk7()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_BasePl(P, 'L,Del7,Gk7');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '25');
        Observer.Expect('s3Name', 'N25');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '76:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R6;C6;R6;C6;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
#else
        Observer.Expect('s3Log', '102:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R6;C6;R6;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R22;R23;R24;R25;R6;R5;R4;R3;R2;R1;R6;R6;C6;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BaseFn_41Rows_View_LInsL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ins,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LInsGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ins,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LModNL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,ModN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LModNGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,ModN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LDelNL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,DelN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LDelNGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,DelN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LDel7L()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Del7,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LDel7Gk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Del7,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Col', 'v5');
        Observer.Expect('s3Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LInsL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Ins,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LInsGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Ins,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LModNL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,ModN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LModNGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,ModN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LDelNL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,DelN,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LDelNGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,DelN,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LDel7L()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Del7,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LDel7Gk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Del7,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '5');
        Observer.Expect('s3Name', 'N5');
        Observer.Expect('s3Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LInsGkNew()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Ins,GkNew');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LModNGkN()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,ModN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'M');
        Observer.Expect('s3Col', 'v41');
        Observer.Expect('s3Log', '205:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BaseFn_41Rows_View_LDelNGkN()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,DelN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '40');
        Observer.Expect('s3Name', 'N40');
        Observer.Expect('s3Col', 'v40');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '408:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R40;F40;C40;F40;R40;F40;C40;F40;R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40');
#else
        Observer.Expect('s3Log', '489:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R40;F40;C40;F40;R40;F40;R39;F39;R38;F38;R37;F37;R36;F36;R35;F35;R34;F34;R33;F33;R32;F32;R31;F31;R30;F30;R29;F29;R28;F28;R27;F27;R26;F26;R25;F25;R24;F24;R23;F23;R22;F22;R21;F21;R20;F20;R40;R40;F40;C40;F40;R20;R19;F19;R18;F18;R17;F17;R16;F16;R15;F15;R14;F14;R13;F13;R12;F12;R11;F11;R10;F10;R9;F9;R8;F8;R7;F7;R6;F6;R5;F5;R4;F4;R3;F3;R2;F2;R1;F1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R7;R7;F7;C7;F7;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BaseFn_41Rows_View_LDel7Gk7()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BaseFn(P, 'L,Del7,Gk7');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Col', 'v41');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '208:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R6;F6;C6;F6;R6;F6;C6;F6;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
#else
        Observer.Expect('s3Log', '291:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5;R6;R6;F6;C6;F6;R6;F6;C6;F6;R6;F6;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R6;R5;F5;R4;F4;R3;F3;R2;F2;R1;F1;R6;R6;F6;C6;F6;R8;R8;F8;C8;F8;R9;R9;F9;C9;F9;R10;R10;F10;C10;F10;R11;R11;F11;C11;F11;R12;R12;F12;C12;F12;R13;R13;F13;C13;F13;R14;R14;F14;C14;F14;R15;R15;F15;C15;F15;R16;R16;F16;C16;F16;R17;R17;F17;C17;F17;R18;R18;F18;C18;F18;R19;R19;F19;C19;F19;R20;R20;F20;C20;F20;R21;R21;F21;C21;F21;R22;R22;F22;C22;F22;R23;R23;F23;C23;F23;R24;R24;F24;C24;F24;R25;R25;F25;C25;F25;R26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R26;R26;F26;C26;F26;R27;R27;F27;C27;F27;R28;R28;F28;C28;F28;R29;R29;F29;C29;F29;R30;R30;F30;C30;F30;R31;R31;F31;C31;F31;R32;R32;F32;C32;F32;R33;R33;F33;C33;F33;R34;R34;F34;C34;F34;R35;R35;F35;C35;F35;R36;R36;F36;C36;F36;R37;R37;F37;C37;F37;R38;R38;F38;C38;F38;R39;R39;F39;C39;F39;R40;R40;F40;C40;F40;R41;R41;F41;C41;F41');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BasePl_41Rows_View_LInsGkNew()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Ins,GkNew');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Ins');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
        Observer.Expect('s3Log', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LModNGkN()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,ModN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'ModN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'Yes');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'M');
        Observer.Expect('s3Log', '123:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Write_BasePl_41Rows_View_LDelNGkN()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,DelN,GkN');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'DelN');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '40');
        Observer.Expect('s3Name', 'N40');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '244:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R40;C40;R40;C40;R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40');
#else
        Observer.Expect('s3Log', '285:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R40;C40;R40;R39;R38;R37;R36;R35;R34;R33;R32;R31;R30;R29;R28;R27;R26;R25;R24;R23;R22;R21;R20;R40;R40;C40;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Write_BasePl_41Rows_View_LDel7Gk7()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_BasePl(P, 'L,Del7,Gk7');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Del7');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('s3', 'No');
        Observer.Expect('s3Row', '41');
        Observer.Expect('s3Name', 'N41');
#if BC28PLUS and not BC29PLUS
        Observer.Expect('s3Log', '124:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R6;C6;R6;C6;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
#else
        Observer.Expect('s3Log', '167:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R6;C6;R6;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R21;R22;R23;R24;R25;R26;R6;R5;R4;R3;R2;R1;R6;R6;C6;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R40;C40;R41;R41;C41');
#endif
        Observer.Verify();
    end;




    [Test]
    procedure Shape_PartFn_25Rows_View_LL()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_PartFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '47:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Part', '25');
        Observer.Expect('s1Log', '17:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25;P25;Q25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Part', '25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartFn_25Rows_View_LGk5()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_PartFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '47:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Part', '25');
        Observer.Expect('s1Log', '17:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25;P25;Q25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Part', '5');
        Observer.Expect('s2Log', '35:R1;R1;F1;C1;F1;P1;Q1;R2;R2;F2;C2;F2;P2;Q2;R3;R3;F3;C3;F3;P3;Q3;R4;R4;F4;C4;F4;P4;Q4;R5;R5;F5;C5;F5;P5;Q5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartPl_25Rows_View_LL()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_PartPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '25:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Part', '25');
        Observer.Expect('s1Log', '10:R20;R21;R22;R23;R24;R25;R25;C25;P25;Q25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Part', '25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartPl_25Rows_View_LGk5()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_PartPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '25:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Part', '25');
        Observer.Expect('s1Log', '10:R20;R21;R22;R23;R24;R25;R25;C25;P25;Q25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Part', '5');
        Observer.Expect('s2Log', '25:R1;R1;C1;P1;Q1;R2;R2;C2;P2;Q2;R3;R3;C3;P3;Q3;R4;R4;C4;P4;Q4;R5;R5;C5;P5;Q5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindFn_25Rows_View_LL()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_FindFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '22:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=0;F(=)=Yes;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindFn_25Rows_View_LGk5()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_FindFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '22:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=0;F(=)=Yes;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '30:R1;F(=)=Yes;R1;F1;C1;F1;R2;F(=)=Yes;R2;F2;C2;F2;R3;F(=)=Yes;R3;F3;C3;F3;R4;F(=)=Yes;R4;F4;C4;F4;R5;F(=)=Yes;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindPl_25Rows_View_LL()
    var
        P: TestPage "LAL Find Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_FindPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '15:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=0;F(=)=Yes;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindPl_25Rows_View_LGk5()
    var
        P: TestPage "LAL Find Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_FindPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '15:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=0;F(=)=Yes;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '20:R1;F(=)=Yes;R1;C1;R2;F(=)=Yes;R2;C2;R3;F(=)=Yes;R3;C3;R4;F(=)=Yes;R4;C4;R5;F(=)=Yes;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrFn_25Rows_View_LL()
    var
        P: TestPage "LAL NoCurr Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoCurrFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '11:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrFn_25Rows_View_LGk5()
    var
        P: TestPage "LAL NoCurr Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoCurrFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '11:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrPl_25Rows_View_LL()
    var
        P: TestPage "LAL NoCurr Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoCurrPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '6:R20;R21;R22;R23;R24;R25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrPl_25Rows_View_LGk5()
    var
        P: TestPage "LAL NoCurr Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoCurrPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '6:R20;R21;R22;R23;R24;R25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigFn_25Rows_View_LL()
    var
        P: TestPage "LAL NoTrig Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoTrigFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '20:F1;F2;F3;F4;F5;F6;F7;F8;F9;F10;F11;F12;F13;F14;F15;F16;F17;F18;F19;F20');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '5:F21;F22;F23;F24;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigFn_25Rows_View_LGk5()
    var
        P: TestPage "LAL NoTrig Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoTrigFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '20:F1;F2;F3;F4;F5;F6;F7;F8;F9;F10;F11;F12;F13;F14;F15;F16;F17;F18;F19;F20');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '5:F21;F22;F23;F24;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigPl_25Rows_View_LL()
    var
        P: TestPage "LAL NoTrig Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoTrigPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '0:');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '0:');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigPl_25Rows_View_LGk5()
    var
        P: TestPage "LAL NoTrig Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_NoTrigPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '0:');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '0:');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_25Rows_View_LL()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_EditFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_25Rows_View_LGk5()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(25);
        P.OpenView();
        Ops_EditFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_25Rows_Edit_LL()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(25);
        P.OpenEdit();
        Ops_EditFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '19:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;F0;C0;F0;R25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '11:F0;C0;F0;F0;C0;F0;R25;R25;F25;C25;F25');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_25Rows_Edit_LGk5()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(25);
        P.OpenEdit();
        Ops_EditFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '19:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;F0;C0;F0;R25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_25Rows_View_LL()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_EditPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_25Rows_View_LGk5()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(25);
        P.OpenView();
        Ops_EditPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_25Rows_Edit_LL()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(25);
        P.OpenEdit();
        Ops_EditPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '10:R20;R21;R22;R23;R24;R25;C0;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '5:C0;C0;R25;R25;C25');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_25Rows_Edit_LGk5()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(25);
        P.OpenEdit();
        Ops_EditPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '10:R20;R21;R22;R23;R24;R25;C0;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartFn_41Rows_View_LL()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_PartFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '47:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Part', '41');
        Observer.Expect('s1Log', '49:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41;P41;Q41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Part', '41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartFn_41Rows_View_LGk5()
    var
        P: TestPage "LAL Part Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_PartFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '47:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Part', '41');
        Observer.Expect('s1Log', '49:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41;P41;Q41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Part', '5');
        Observer.Expect('s2Log', '35:R1;R1;F1;C1;F1;P1;Q1;R2;R2;F2;C2;F2;P2;Q2;R3;R3;F3;C3;F3;P3;Q3;R4;R4;F4;C4;F4;P4;Q4;R5;R5;F5;C5;F5;P5;Q5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartPl_41Rows_View_LL()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_PartPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '25:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Part', '41');
        Observer.Expect('s1Log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41;P41;Q41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Part', '41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_PartPl_41Rows_View_LGk5()
    var
        P: TestPage "LAL Part Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_PartPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openPart', '1');
        Observer.Expect('openLog', '25:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;P1;Q1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Part', '41');
        Observer.Expect('s1Log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41;P41;Q41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Part', '5');
        Observer.Expect('s2Log', '25:R1;R1;C1;P1;Q1;R2;R2;C2;P2;Q2;R3;R3;C3;P3;Q3;R4;R4;C4;P4;Q4;R5;R5;C5;P5;Q5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindFn_41Rows_View_LL()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_FindFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '70:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=1;R26;F26;N(1)=1;R27;F27;N(1)=1;R28;F28;N(1)=1;R29;F29;N(1)=1;R30;F30;N(1)=1;R31;F31;N(1)=1;R32;F32;N(1)=1;R33;F33;N(1)=1;R34;F34;N(1)=1;R35;F35;N(1)=1;R36;F36;N(1)=1;R37;F37;N(1)=1;R38;F38;N(1)=1;R39;F39;N(1)=1;R40;F40;N(1)=1;R41;F41;N(1)=0;F(=)=Yes;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindFn_41Rows_View_LGk5()
    var
        P: TestPage "LAL Find Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_FindFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '67:F(=><)=Yes;R1;F1;N(1)=1;R2;F2;N(1)=1;R3;F3;N(1)=1;R4;F4;N(1)=1;R5;F5;N(1)=1;R6;F6;N(1)=1;R7;F7;N(1)=1;R8;F8;N(1)=1;R9;F9;N(1)=1;R10;F10;N(1)=1;R11;F11;N(1)=1;R12;F12;N(1)=1;R13;F13;N(1)=1;R14;F14;N(1)=1;R15;F15;N(1)=1;R16;F16;N(1)=1;R17;F17;N(1)=1;R18;F18;N(1)=1;R19;F19;N(1)=1;R20;F20;R1;N(-1)=0;F(=)=Yes;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '70:R20;N(1)=1;R21;F21;N(1)=1;R22;F22;N(1)=1;R23;F23;N(1)=1;R24;F24;N(1)=1;R25;F25;N(1)=1;R26;F26;N(1)=1;R27;F27;N(1)=1;R28;F28;N(1)=1;R29;F29;N(1)=1;R30;F30;N(1)=1;R31;F31;N(1)=1;R32;F32;N(1)=1;R33;F33;N(1)=1;R34;F34;N(1)=1;R35;F35;N(1)=1;R36;F36;N(1)=1;R37;F37;N(1)=1;R38;F38;N(1)=1;R39;F39;N(1)=1;R40;F40;N(1)=1;R41;F41;N(1)=0;F(=)=Yes;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '30:R1;F(=)=Yes;R1;F1;C1;F1;R2;F(=)=Yes;R2;F2;C2;F2;R3;F(=)=Yes;R3;F3;C3;F3;R4;F(=)=Yes;R4;F4;C4;F4;R5;F(=)=Yes;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindPl_41Rows_View_LL()
    var
        P: TestPage "LAL Find Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_FindPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '47:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_FindPl_41Rows_View_LGk5()
    var
        P: TestPage "LAL Find Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_FindPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '45:F(=><)=Yes;R1;N(1)=1;R2;N(1)=1;R3;N(1)=1;R4;N(1)=1;R5;N(1)=1;R6;N(1)=1;R7;N(1)=1;R8;N(1)=1;R9;N(1)=1;R10;N(1)=1;R11;N(1)=1;R12;N(1)=1;R13;N(1)=1;R14;N(1)=1;R15;N(1)=1;R16;N(1)=1;R17;N(1)=1;R18;N(1)=1;R19;N(1)=1;R20;R1;N(-1)=0;F(=)=Yes;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '47:R20;N(1)=1;R21;N(1)=1;R22;N(1)=1;R23;N(1)=1;R24;N(1)=1;R25;N(1)=1;R26;N(1)=1;R27;N(1)=1;R28;N(1)=1;R29;N(1)=1;R30;N(1)=1;R31;N(1)=1;R32;N(1)=1;R33;N(1)=1;R34;N(1)=1;R35;N(1)=1;R36;N(1)=1;R37;N(1)=1;R38;N(1)=1;R39;N(1)=1;R40;N(1)=1;R41;N(1)=0;F(=)=Yes;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '20:R1;F(=)=Yes;R1;C1;R2;F(=)=Yes;R2;C2;R3;F(=)=Yes;R3;C3;R4;F(=)=Yes;R4;C4;R5;F(=)=Yes;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrFn_41Rows_View_LL()
    var
        P: TestPage "LAL NoCurr Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoCurrFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrFn_41Rows_View_LGk5()
    var
        P: TestPage "LAL NoCurr Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoCurrFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '41:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '43:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrPl_41Rows_View_LL()
    var
        P: TestPage "LAL NoCurr Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoCurrPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoCurrPl_41Rows_View_LGk5()
    var
        P: TestPage "LAL NoCurr Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoCurrPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '21:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '22:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigFn_41Rows_View_LL()
    var
        P: TestPage "LAL NoTrig Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoTrigFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '20:F1;F2;F3;F4;F5;F6;F7;F8;F9;F10;F11;F12;F13;F14;F15;F16;F17;F18;F19;F20');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '21:F21;F22;F23;F24;F25;F26;F27;F28;F29;F30;F31;F32;F33;F34;F35;F36;F37;F38;F39;F40;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigFn_41Rows_View_LGk5()
    var
        P: TestPage "LAL NoTrig Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoTrigFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '20:F1;F2;F3;F4;F5;F6;F7;F8;F9;F10;F11;F12;F13;F14;F15;F16;F17;F18;F19;F20');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '21:F21;F22;F23;F24;F25;F26;F27;F28;F29;F30;F31;F32;F33;F34;F35;F36;F37;F38;F39;F40;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigPl_41Rows_View_LL()
    var
        P: TestPage "LAL NoTrig Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoTrigPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '0:');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '0:');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_NoTrigPl_41Rows_View_LGk5()
    var
        P: TestPage "LAL NoTrig Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_NoTrigPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '0:');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '0:');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_41Rows_View_LL()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_EditFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_41Rows_View_LGk5()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(41);
        P.OpenView();
        Ops_EditFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_41Rows_Edit_LL()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(41);
        P.OpenEdit();
        Ops_EditFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '51:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;F0;C0;F0;R41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '11:F0;C0;F0;F0;C0;F0;R41;R41;F41;C41;F41');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditFn_41Rows_Edit_LGk5()
    var
        P: TestPage "LAL Edit Fn";
    begin
        Initialize(41);
        P.OpenEdit();
        Ops_EditFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '51:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;F0;C0;F0;R41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_41Rows_View_LL()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_EditPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_41Rows_View_LGk5()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenView();
        Ops_EditPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_41Rows_Edit_LL()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Ops_EditPl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '5:C0;C0;R41;R41;C41');
        Observer.Verify();
    end;

    [Test]
    procedure Shape_EditPl_41Rows_Edit_LGk5()
    var
        P: TestPage "LAL Edit Pl";
    begin
        Initialize(41);
        P.OpenEdit();
        Ops_EditPl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '26:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;C0;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_25Rows_LookupVar_LL()
    var
        List: Page "LAL Base Fn";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,L';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_25Rows_LookupVar_LGk5()
    var
        List: Page "LAL Base Fn";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,Gk5';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_25Rows_RunModal_LL()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,L';
        Result := Page.RunModal(Page::"LAL Base Fn", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_25Rows_RunModal_LGk5()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,Gk5';
        Result := Page.RunModal(Page::"LAL Base Fn", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BaseFn')]
    procedure Route_BaseFn_25Rows_PageRun_LL()
    begin
        Initialize(25);
        Script := 'L,L';
        Page.Run(Page::"LAL Base Fn");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Col', 'v25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BaseFn')]
    procedure Route_BaseFn_25Rows_PageRun_LGk5()
    begin
        Initialize(25);
        Script := 'L,Gk5';
        Page.Run(Page::"LAL Base Fn");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Col', 'v25');
        Observer.Expect('s1Log', '15:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R25;F25;C25;F25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_25Rows_LookupVar_LL()
    var
        List: Page "LAL Base Pl";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,L';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_25Rows_LookupVar_LGk5()
    var
        List: Page "LAL Base Pl";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,Gk5';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_25Rows_RunModal_LL()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,L';
        Result := Page.RunModal(Page::"LAL Base Pl", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_25Rows_RunModal_LGk5()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(25);
        Script := 'L,Gk5';
        Result := Page.RunModal(Page::"LAL Base Pl", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BasePl')]
    procedure Route_BasePl_25Rows_PageRun_LL()
    begin
        Initialize(25);
        Script := 'L,L';
        Page.Run(Page::"LAL Base Pl");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '25');
        Observer.Expect('s2Name', 'N25');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BasePl')]
    procedure Route_BasePl_25Rows_PageRun_LGk5()
    begin
        Initialize(25);
        Script := 'L,Gk5';
        Page.Run(Page::"LAL Base Pl");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '25');
        Observer.Expect('s1Name', 'N25');
        Observer.Expect('s1Log', '8:R20;R21;R22;R23;R24;R25;R25;C25');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_41Rows_LookupVar_LL()
    var
        List: Page "LAL Base Fn";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,L';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_41Rows_LookupVar_LGk5()
    var
        List: Page "LAL Base Fn";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,Gk5';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_41Rows_RunModal_LL()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,L';
        Result := Page.RunModal(Page::"LAL Base Fn", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BaseFn')]
    procedure Route_BaseFn_41Rows_RunModal_LGk5()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,Gk5';
        Result := Page.RunModal(Page::"LAL Base Fn", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BaseFn')]
    procedure Route_BaseFn_41Rows_PageRun_LL()
    begin
        Initialize(41);
        Script := 'L,L';
        Page.Run(Page::"LAL Base Fn");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Col', 'v41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BaseFn')]
    procedure Route_BaseFn_41Rows_PageRun_LGk5()
    begin
        Initialize(41);
        Script := 'L,Gk5';
        Page.Run(Page::"LAL Base Fn");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Col', 'v41');
        Observer.Expect('s1Log', '47:R20;R21;F21;R22;F22;R23;F23;R24;F24;R25;F25;R26;F26;R27;F27;R28;F28;R29;F29;R30;F30;R31;F31;R32;F32;R33;F33;R34;F34;R35;F35;R36;F36;R37;F37;R38;F38;R39;F39;R40;F40;R41;F41;R41;F41;C41;F41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_41Rows_LookupVar_LL()
    var
        List: Page "LAL Base Pl";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,L';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_41Rows_LookupVar_LGk5()
    var
        List: Page "LAL Base Pl";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,Gk5';
        List.Editable(false);
        List.LookupMode(true);
        Result := List.RunModal();
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_41Rows_RunModal_LL()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,L';
        Result := Page.RunModal(Page::"LAL Base Pl", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HModal_BasePl')]
    procedure Route_BasePl_41Rows_RunModal_LGk5()
    var
        Row: Record "LAL Row";
        Result: Action;
    begin
        Initialize(41);
        Script := 'L,Gk5';
        Result := Page.RunModal(Page::"LAL Base Pl", Row);
        Observer.Observe('action', Format(Result));
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BasePl')]
    procedure Route_BasePl_41Rows_PageRun_LL()
    begin
        Initialize(41);
        Script := 'L,L';
        Page.Run(Page::"LAL Base Pl");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '41');
        Observer.Expect('s2Name', 'N41');
        Observer.Expect('s2Log', '0:');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRun_BasePl')]
    procedure Route_BasePl_41Rows_PageRun_LGk5()
    begin
        Initialize(41);
        Script := 'L,Gk5';
        Page.Run(Page::"LAL Base Pl");
        Observer.Observe('afterLog', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '41');
        Observer.Expect('s1Name', 'N41');
        Observer.Expect('s1Log', '24:R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R41;C41');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Expect('afterLog', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Rows20_BaseFn_20Rows_View_LL()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(20);
        P.OpenView();
        Ops_BaseFn(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '20');
        Observer.Expect('s1Name', 'N20');
        Observer.Expect('s1Col', 'v20');
        Observer.Expect('s1Log', '5:R20;R20;F20;C20;F20');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '20');
        Observer.Expect('s2Name', 'N20');
        Observer.Expect('s2Col', 'v20');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Rows20_BaseFn_20Rows_View_LGk5()
    var
        P: TestPage "LAL Base Fn";
    begin
        Initialize(20);
        P.OpenView();
        Ops_BaseFn(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openCol', 'v1');
        Observer.Expect('openLog', '45:R1;F1;R2;F2;R3;F3;R4;F4;R5;F5;R6;F6;R7;F7;R8;F8;R9;F9;R10;F10;R11;F11;R12;F12;R13;F13;R14;F14;R15;F15;R16;F16;R17;F17;R18;F18;R19;F19;R20;F20;R1;R1;F1;C1;F1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '20');
        Observer.Expect('s1Name', 'N20');
        Observer.Expect('s1Col', 'v20');
        Observer.Expect('s1Log', '5:R20;R20;F20;C20;F20');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Col', 'v5');
        Observer.Expect('s2Log', '25:R1;R1;F1;C1;F1;R2;R2;F2;C2;F2;R3;R3;F3;C3;F3;R4;R4;F4;C4;F4;R5;R5;F5;C5;F5');
        Observer.Verify();
    end;

    [Test]
    procedure Rows20_BasePl_20Rows_View_LL()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Ops_BasePl(P, 'L,L');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '20');
        Observer.Expect('s1Name', 'N20');
        Observer.Expect('s1Log', '3:R20;R20;C20');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '20');
        Observer.Expect('s2Name', 'N20');
        Observer.Expect('s2Log', '0:');
        Observer.Verify();
    end;

    [Test]
    procedure Rows20_BasePl_20Rows_View_LGk5()
    var
        P: TestPage "LAL Base Pl";
    begin
        Initialize(20);
        P.OpenView();
        Ops_BasePl(P, 'L,Gk5');
        P.Close();
        Observer.Expect('open', '');
        Observer.Expect('openRow', '1');
        Observer.Expect('openName', 'N1');
        Observer.Expect('openLog', '23:R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1');
        Observer.Expect('s1', 'Yes');
        Observer.Expect('s1Row', '20');
        Observer.Expect('s1Name', 'N20');
        Observer.Expect('s1Log', '3:R20;R20;C20');
        Observer.Expect('s2', 'Yes');
        Observer.Expect('s2Row', '5');
        Observer.Expect('s2Name', 'N5');
        Observer.Expect('s2Log', '15:R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5');
        Observer.Verify();
    end;

}
