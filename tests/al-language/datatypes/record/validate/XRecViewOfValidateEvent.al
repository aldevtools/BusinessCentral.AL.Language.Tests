// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 91371..91389 (XV Row, XV TRow, XV Mode, XV Row Ext, XV Log, XV Subs, XV Subs Val, XV Subs Man, XV Chg, XV Chg2, XV Edit, XV Edit Tmp, XV Edit Plain, XV Link, XV Link Tmp, XV Parent, XV Tests)
// local object: the view of the xRec handed to validate events, field triggers and table procedures is under test
// Probe (al-runner issue 6924, runner PR 10963): the view of xRec (filters, current key, order, marked-only, marks, count) when the
//   validated record has a non-default view, and the field classes that reach the event. Rows A(Val a), B(b), C(a). Each reader logs
//   'tag xRec | Rec' with the view and the values: B = OnBeforeValidateEvent, A = OnAfterValidateEvent, BX/AX/TX = table procedure ReadX
//   called from them, T = OnValidate of the table field, EB/EA = OnBeforeValidate/OnAfterValidate of a table extension.
//   View lines: V1 = SetRange(Val,'a'); V2 = SetCurrentKey(Val) + Ascending(false) + Mark(true) + MarkedOnly(true).
// Result (measured, identical on 27.5, 28.5 and 29.0):
//   Base rule (every cell below that is not named as an exception): stored record, xRec shares the view of Rec (filters, key, order, marked
//   only, marks); declared temporary record or TableType = Temporary table: xRec has the DEFAULT view (no filter, primary key, ascending,
//   no marks, all rows), Rec keeps its view. The values of xRec are the fields before the call, also edits made before it.
//   Same rule: Before and After event, the table's own field trigger, extension triggers, Record.Validate, FieldRef.Validate on a RecordRef
//   copy, nested Validate, TestPage field write, page action, stored page and SourceTableTemporary page (with SourceTableView), a page opened
//   with RunPageLink (stored page: xRec has the link filter; temporary page: xRec is default and does not carry the link filter), statically
//   and manually bound subscribers, a record changed before the call.
//   Exceptions: Validate called from the table's own code (xRec has no field values; view by the base rule); a subscriber with Rec and xRec
//   by value (stored: both have the default view; a table with TableType = Temporary: both are empty buffers with the field values; a temporary variable of a stored table: the record counts the rows of the STORED table, see XRecViewValidateFromTableTrigger.al TempStored2 cells); Validate of an Integer
//   FlowField raises after the events ran (FlowFieldValidation).
//   Field classes Decimal, Date, Boolean, Option, Enum, Guid, Blob, Media, FlowFilter, with and without a field trigger: xRec before image
//   and the base rule. A subscriber that changes the view of xRec: temporary record, the change is seen by every later reader of the same
//   Validate (second subscriber, field trigger, table procedure, After event) and not by Rec; stored record, the change is the change of the
//   view of Rec too and stays in the caller's variable.
// Not measured: Rename, Modify(true), a page SubPageLink on a part (see XRecViewPartSubPageLink.al), a report or query source, Validate of a Decimal FlowField (BC raises an internal
//   exception), extension fields and extension triggers in another app, extension-added fields, extension order inside one app, a Validate from a page of an extension field.
// BC versions: 27, 28, 29

enum 91372 "XV Mode"
{
    value(0; A) { }
    value(1; B) { }
    value(2; C) { }
}

table 91373 "XV TRow"
{
    TableType = Temporary;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; Trg; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TX');
            end;
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XV Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + '] k=' + CurrentKey() + ' asc=' + Format(Ascending()) + ' mo=' + Format(MarkedOnly()) + ' mk=' + Format(Mark()) + ' n=' + Format(Count()) + ' ' + "Code" + '/' + Val + '/' + Name + '/' + Trg);
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure ValidateOwn()
    begin
        Validate(Name, 'n');
    end;
}

table 91371 "XV Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; Trg; Text[30]) { trigger OnValidate() begin L.Put('T Trg ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(5; Nest; Text[30]) { trigger OnValidate() begin Validate(Name, 'nest'); end; }
        field(6; Aux; Text[30]) { }
        field(7; NameM; Text[30]) { }
        field(8; NameV; Text[30]) { }
        field(9; Chg; Text[30]) { trigger OnValidate() begin L.Put('T Chg ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(10; NestA; Text[30]) { trigger OnValidate() begin Validate(Aux, 'nest'); end; }
        field(20; Num; Decimal) {   }
        field(21; NumT; Decimal) {  trigger OnValidate() begin L.Put('T NumT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(22; Dt; Date) {   }
        field(23; DtT; Date) {  trigger OnValidate() begin L.Put('T DtT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(24; Flag; Boolean) {   }
        field(25; FlagT; Boolean) {  trigger OnValidate() begin L.Put('T FlagT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(26; Opt; Option) { OptionMembers = A,B,C;  }
        field(27; OptT; Option) { OptionMembers = A,B,C; trigger OnValidate() begin L.Put('T OptT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(28; En; Enum "XV Mode") {   }
        field(29; EnT; Enum "XV Mode") {  trigger OnValidate() begin L.Put('T EnT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(30; Gid; Guid) {   }
        field(31; GidT; Guid) {  trigger OnValidate() begin L.Put('T GidT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(32; Bl; Blob) {   }
        field(33; BlT; Blob) {  trigger OnValidate() begin L.Put('T BlT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(34; Md; Media) {   }
        field(35; MdT; Media) {  trigger OnValidate() begin L.Put('T MdT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(36; FF; Code[20]) { FieldClass = FlowFilter;  }
        field(37; FFT; Code[20]) { FieldClass = FlowFilter; trigger OnValidate() begin L.Put('T FFT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(38; Cnt; Integer) { FieldClass = FlowField; CalcFormula = count("XV Row" where(Val = field(FF)));  }
        field(39; CntT; Integer) { FieldClass = FlowField; CalcFormula = count("XV Row" where(Val = field(FF))); trigger OnValidate() begin L.Put('T CntT ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XV Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + '] k=' + CurrentKey() + ' asc=' + Format(Ascending()) + ' mo=' + Format(MarkedOnly()) + ' mk=' + Format(Mark()) + ' n=' + Format(Count()) + ' ' + "Code" + '/' + Val + '/' + Name + '/' + Trg + '/' + Aux + Extra());
    end;

    procedure Extra(): Text
    begin
        case L.GetFld() of
            'Num':
                exit(' Num=' + Format(Num));
            'NumT':
                exit(' NumT=' + Format(NumT));
            'Dt':
                exit(' Dt=' + Format(Dt));
            'DtT':
                exit(' DtT=' + Format(DtT));
            'Flag':
                exit(' Flag=' + Format(Flag));
            'FlagT':
                exit(' FlagT=' + Format(FlagT));
            'Opt':
                exit(' Opt=' + Format(Opt));
            'OptT':
                exit(' OptT=' + Format(OptT));
            'En':
                exit(' En=' + Format(En));
            'EnT':
                exit(' EnT=' + Format(EnT));
            'Gid':
                exit(' Gid=' + CopyStr(Format(Gid), 2, 4));
            'GidT':
                exit(' GidT=' + CopyStr(Format(GidT), 2, 4));
            'Bl':
                exit(' Bl=' + Format(Bl.HasValue()));
            'BlT':
                exit(' BlT=' + Format(BlT.HasValue()));
            'Md':
                exit(' Md=' + Format(Md.HasValue()));
            'MdT':
                exit(' MdT=' + Format(MdT.HasValue()));
            'FF':
                exit(' FF=' + GetFilter(FF));
            'FFT':
                exit(' FFT=' + GetFilter(FFT));
            'Cnt':
                exit(' Cnt=' + Format(Cnt));
            'CntT':
                exit(' CntT=' + Format(CntT));
        end;
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure ValidateOwn()
    begin
        Validate(Name, 'n');
    end;

    procedure ValidateOwnAux()
    begin
        Validate(Aux, 'n');
    end;

}

tableextension 91374 "XV Row Ext" extends "XV Row"
{
    fields
    {
        modify(Aux)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('EB ' + xRec.Snap() + ' | ' + Snap());
                ReadX('EBX');
            end;

            trigger OnAfterValidate()
            begin
                L.Put('EA ' + xRec.Snap() + ' | ' + Snap());
                ReadX('EAX');
            end;
        }
    }

    var
        L: Codeunit "XV Log";
}

page 91381 "XV Edit"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "XV Row";
    SourceTableView = sorting(Val) order(descending) where(Val = const('a'));
    layout
    {
        area(content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Val; Rec.Val) { }
                field(Name; Rec.Name) { }
                field(Trg; Rec.Trg) { }
                field(Aux; Rec.Aux) { }
                field(Nest; Rec.Nest) { }
                field(NestA; Rec.NestA) { }
                field(NameM; Rec.NameM) { }
                field(Chg; Rec.Chg) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DoValidate)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Name, 'act');
                end;
            }
            action(DoValidateAux)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Aux, 'act');
                end;
            }
        }
    }
}

page 91382 "XV Edit Tmp"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "XV Row";
    SourceTableView = sorting(Val) order(descending) where(Val = const('a'));
    SourceTableTemporary = true;
    layout
    {
        area(content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Val; Rec.Val) { }
                field(Name; Rec.Name) { }
                field(Trg; Rec.Trg) { }
                field(Aux; Rec.Aux) { }
                field(Nest; Rec.Nest) { }
                field(NestA; Rec.NestA) { }
                field(NameM; Rec.NameM) { }
                field(Chg; Rec.Chg) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DoValidate)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Name, 'act');
                end;
            }
            action(DoValidateAux)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Aux, 'act');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Add('A', 'a');
        Add('B', 'b');
        Add('C', 'a');
    end;

    local procedure Add(C: Code[20]; V: Code[20])
    begin
        Rec.Init();
        Rec."Code" := C;
        Rec.Val := V;
        Rec.Name := 'x';
        Rec.Insert();
    end;
}

page 91383 "XV Edit Plain"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "XV Row";
    layout
    {
        area(content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Val; Rec.Val) { }
                field(Name; Rec.Name) { }
                field(Trg; Rec.Trg) { }
                field(Aux; Rec.Aux) { }
                field(Nest; Rec.Nest) { }
                field(NestA; Rec.NestA) { }
                field(NameM; Rec.NameM) { }
                field(Chg; Rec.Chg) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DoValidate)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Name, 'act');
                end;
            }
            action(DoValidateAux)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Aux, 'act');
                end;
            }
        }
    }
}

page 91384 "XV Link"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "XV Row";
    layout
    {
        area(content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Val; Rec.Val) { }
                field(Name; Rec.Name) { }
                field(Trg; Rec.Trg) { }
                field(Aux; Rec.Aux) { }
                field(Nest; Rec.Nest) { }
                field(NestA; Rec.NestA) { }
                field(NameM; Rec.NameM) { }
                field(Chg; Rec.Chg) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DoValidate)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Name, 'act');
                end;
            }
            action(DoValidateAux)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Aux, 'act');
                end;
            }
        }
    }
}

page 91385 "XV Link Tmp"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "XV Row";
    SourceTableTemporary = true;
    layout
    {
        area(content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
                field(Val; Rec.Val) { }
                field(Name; Rec.Name) { }
                field(Trg; Rec.Trg) { }
                field(Aux; Rec.Aux) { }
                field(Nest; Rec.Nest) { }
                field(NestA; Rec.NestA) { }
                field(NameM; Rec.NameM) { }
                field(Chg; Rec.Chg) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(DoValidate)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Name, 'act');
                end;
            }
            action(DoValidateAux)
            {
                trigger OnAction()
                begin
                    Rec.Validate(Aux, 'act');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Add('A', 'a');
        Add('B', 'b');
        Add('C', 'a');
    end;

    local procedure Add(C: Code[20]; V: Code[20])
    begin
        Rec.Init();
        Rec."Code" := C;
        Rec.Val := V;
        Rec.Name := 'x';
        Rec.Insert();
    end;
}

page 91386 "XV Parent"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "XV Row";
    layout
    {
        area(content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(OpenLink)
            {
                RunObject = page "XV Link";
                RunPageLink = Val = field("Code");
            }
            action(OpenLinkTmp)
            {
                RunObject = page "XV Link Tmp";
                RunPageLink = Val = field("Code");
            }
            action(OpenLinkView)
            {
                RunObject = page "XV Edit";
                RunPageLink = Val = field("Code");
            }
            action(OpenLinkViewTmp)
            {
                RunObject = page "XV Edit Tmp";
                RunPageLink = Val = field("Code");
            }
        }
    }
}

codeunit 91375 "XV Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        ModeB: Text;
        ModeA: Text;
        Fld: Text;

    procedure SetFld(F: Text)
    begin
        Fld := F;
    end;

    procedure GetFld(): Text
    begin
        exit(Fld);
    end;

    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;

    procedure SetModes(B: Text; A: Text)
    begin
        ModeB := B;
        ModeA := A;
    end;

    procedure GetModeB(): Text
    begin
        exit(ModeB);
    end;

    procedure GetModeA(): Text
    begin
        exit(ModeA);
    end;
}

codeunit 91376 "XV Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BName(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AName(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Trg', false, false)]
    local procedure BTrg(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Trg', false, false)]
    local procedure ATrg(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Aux', false, false)]
    local procedure BAux(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Aux', false, false)]
    local procedure AAux(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Nest', false, false)]
    local procedure BNest(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Nest', false, false)]
    local procedure ANest(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'NestA', false, false)]
    local procedure BNestA(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'NestA', false, false)]
    local procedure ANestA(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Num', false, false)]
    local procedure BNum(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Num', false, false)]
    local procedure ANum(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'NumT', false, false)]
    local procedure BNumT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'NumT', false, false)]
    local procedure ANumT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Dt', false, false)]
    local procedure BDt(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Dt', false, false)]
    local procedure ADt(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'DtT', false, false)]
    local procedure BDtT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'DtT', false, false)]
    local procedure ADtT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure BFlag(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure AFlag(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'FlagT', false, false)]
    local procedure BFlagT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'FlagT', false, false)]
    local procedure AFlagT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Opt', false, false)]
    local procedure BOpt(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Opt', false, false)]
    local procedure AOpt(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'OptT', false, false)]
    local procedure BOptT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'OptT', false, false)]
    local procedure AOptT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'En', false, false)]
    local procedure BEn(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'En', false, false)]
    local procedure AEn(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'EnT', false, false)]
    local procedure BEnT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'EnT', false, false)]
    local procedure AEnT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Gid', false, false)]
    local procedure BGid(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Gid', false, false)]
    local procedure AGid(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'GidT', false, false)]
    local procedure BGidT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'GidT', false, false)]
    local procedure AGidT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Bl', false, false)]
    local procedure BBl(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Bl', false, false)]
    local procedure ABl(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'BlT', false, false)]
    local procedure BBlT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'BlT', false, false)]
    local procedure ABlT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Md', false, false)]
    local procedure BMd(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Md', false, false)]
    local procedure AMd(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'MdT', false, false)]
    local procedure BMdT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'MdT', false, false)]
    local procedure AMdT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'FF', false, false)]
    local procedure BFF(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'FF', false, false)]
    local procedure AFF(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'FFT', false, false)]
    local procedure BFFT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'FFT', false, false)]
    local procedure AFFT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Cnt', false, false)]
    local procedure BCnt(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Cnt', false, false)]
    local procedure ACnt(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'CntT', false, false)]
    local procedure BCntT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'CntT', false, false)]
    local procedure ACntT(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV TRow", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BTName(var Rec: Record "XV TRow"; var xRec: Record "XV TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV TRow", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure ATName(var Rec: Record "XV TRow"; var xRec: Record "XV TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV TRow", 'OnBeforeValidateEvent', 'Trg', false, false)]
    local procedure BTTrg(var Rec: Record "XV TRow"; var xRec: Record "XV TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV TRow", 'OnAfterValidateEvent', 'Trg', false, false)]
    local procedure ATTrg(var Rec: Record "XV TRow"; var xRec: Record "XV TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

}

codeunit 91377 "XV Subs Val"
{
    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'NameV', false, false)]
    local procedure BVal(Rec: Record "XV Row"; xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'NameV', false, false)]
    local procedure AVal(Rec: Record "XV Row"; xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;
}

codeunit 91378 "XV Subs Man"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'NameM', false, false)]
    local procedure BMan(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'NameM', false, false)]
    local procedure AMan(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;
}

codeunit 91379 "XV Chg"
{
    procedure Apply(var X: Record "XV Row"; Mode: Text)
    begin
        case Mode of
            'range':
                X.SetRange(Val, 'b');
            'key':
                begin
                    X.SetCurrentKey(Val);
                    X.Ascending(false);
                end;
            'mark':
                begin
                    X.Mark(true);
                    X.MarkedOnly(true);
                end;
            'reset':
                X.Reset();
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Chg', false, false)]
    local procedure B1(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B1in ' + xRec.Snap());
        Apply(xRec, L.GetModeB());
        L.Put('B1out ' + xRec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Chg', false, false)]
    local procedure A1(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A1in ' + xRec.Snap());
        Apply(xRec, L.GetModeA());
        L.Put('A1out ' + xRec.Snap());
    end;
}

codeunit 91380 "XV Chg2"
{
    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnBeforeValidateEvent', 'Chg', false, false)]
    local procedure B2(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('B2 ' + xRec.Snap() + ' | ' + Rec.Snap());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XV Row", 'OnAfterValidateEvent', 'Chg', false, false)]
    local procedure A2(var Rec: Record "XV Row"; var xRec: Record "XV Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XV Log";
    begin
        L.Put('A2 ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('A2X');
    end;
}

codeunit 91387 "XV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XV Log";

    local procedure Add(var R: Record "XV Row"; C: Code[20]; V: Code[20])
    var
        O: OutStream;
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Num := 1.5;
        R.Dt := 20250101D;
        R.Gid := '{11111111-1111-1111-1111-111111111111}';
        R.Bl.CreateOutStream(O);
        O.WriteText('blob');
        R.Insert();
    end;

    local procedure Seed(var R: Record "XV Row")
    begin
        R.Reset();
        R.DeleteAll();
        Add(R, 'A', 'a');
        Add(R, 'B', 'b');
        Add(R, 'C', 'a');
        Log.SetModes('', '');
        Log.SetFld('');
        Log.Take();
    end;

    local procedure TSeed(var R: Record "XV TRow")
    begin
        R.Reset();
        R.DeleteAll();
        TAdd(R, 'A', 'a');
        TAdd(R, 'B', 'b');
        TAdd(R, 'C', 'a');
        Log.Take();
    end;

    local procedure TAdd(var R: Record "XV TRow"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    local procedure V1(var R: Record "XV Row")
    begin
        R.SetRange(Val, 'a');
    end;

    local procedure V2(var R: Record "XV Row")
    begin
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
    end;

    local procedure TV1(var R: Record "XV TRow")
    begin
        R.SetRange(Val, 'a');
    end;

    local procedure TV2(var R: Record "XV TRow")
    begin
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
    end;

    [Test]
    procedure Rec_Stored_V1()
    // CLAIM: R.Validate(Name, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Stored_V2()
    // CLAIM: R.Validate(Name, 'n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Temp_V1()
    // CLAIM: R.Validate(Name, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Temp_V2()
    // CLAIM: R.Validate(Name, 'n'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure FRef_Stored_V1()
    // CLAIM: FR.Validate('n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Name));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure FRef_Stored_V2()
    // CLAIM: FR.Validate('n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Name));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure FRef_Temp_V1()
    // CLAIM: FR.Validate('n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Name));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure FRef_Temp_V2()
    // CLAIM: FR.Validate('n'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Name));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Stored_V1()
    // CLAIM: R.ValidateOwn(); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.ValidateOwn();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Stored_V2()
    // CLAIM: R.ValidateOwn(); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.ValidateOwn();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=No n=1 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=No n=1 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=No n=1 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=No n=1 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Temp_V1()
    // CLAIM: R.ValidateOwn(); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.ValidateOwn();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Temp_V2()
    // CLAIM: R.ValidateOwn(); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.ValidateOwn();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_Stored_V1()
    // CLAIM: R.Validate(Nest, 'x'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Nest, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest//');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_Stored_V2()
    // CLAIM: R.Validate(Nest, 'x'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Nest, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest//');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_Temp_V1()
    // CLAIM: R.Validate(Nest, 'x'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Nest, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/nest//');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_Temp_V2()
    // CLAIM: R.Validate(Nest, 'x'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Nest, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/nest//');
        Observer.Verify();
    end;

    [Test]
    procedure Aux_Stored_V1()
    // CLAIM: R.Validate(Aux, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Aux, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Aux_Stored_V2()
    // CLAIM: R.Validate(Aux, 'n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Aux, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EB [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EBX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EA [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EAX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Aux_Temp_V1()
    // CLAIM: R.Validate(Aux, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Aux, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Aux_Temp_V2()
    // CLAIM: R.Validate(Aux, 'n'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Aux, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Stored_V1()
    // CLAIM: R.Validate(NameM, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        Man: Codeunit "XV Subs Man";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        BindSubscription(Man);
        R.Validate(NameM, 'n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Stored_V2()
    // CLAIM: R.Validate(NameM, 'n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        Man: Codeunit "XV Subs Man";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        BindSubscription(Man);
        R.Validate(NameM, 'n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Temp_V1()
    // CLAIM: R.Validate(NameM, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        Man: Codeunit "XV Subs Man";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        BindSubscription(Man);
        R.Validate(NameM, 'n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Man_Temp_V2()
    // CLAIM: R.Validate(NameM, 'n'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        Man: Codeunit "XV Subs Man";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        BindSubscription(Man);
        R.Validate(NameM, 'n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure ByVal_Stored_V1()
    // CLAIM: R.Validate(NameV, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(NameV, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 //// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 //// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure ByVal_Stored_V2()
    // CLAIM: R.Validate(NameV, 'n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(NameV, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 //// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 //// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure AuxOwn_Stored_V1()
    // CLAIM: R.ValidateOwnAux(); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.ValidateOwnAux();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure AuxOwn_Temp_V1()
    // CLAIM: R.ValidateOwnAux(); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.ValidateOwnAux();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 //// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure NestAux_Stored_V1()
    // CLAIM: R.Validate(NestA, 'x'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(NestA, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EB [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EBX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EA [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EAX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest');
        Observer.Verify();
    end;

    [Test]
    procedure NestAux_Temp_V1()
    // CLAIM: R.Validate(NestA, 'x'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(NestA, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//nest');
        Observer.Verify();
    end;

    [Test]
    procedure FRefAux_Stored_V1()
    // CLAIM: FR.Validate('n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Aux));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure FRefAux_Temp_V1()
    // CLAIM: FR.Validate('n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Aux));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure FRefByVal_Stored_V1()
    // CLAIM: FR.Validate('n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(NameV));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 //// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 //// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure PreName_Stored_V1()
    // CLAIM: R.Validate(Name, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Name := 'pre';
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure PreVal_Stored_V1()
    // CLAIM: R.Validate(Name, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Val := 'b';
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n//');
        Observer.Verify();
    end;

    [Test]
    procedure PreNameAux_Stored_V1()
    // CLAIM: R.Validate(Aux, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Aux := 'pre';
        R.Validate(Aux, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure PreNameMan_Stored_V2()
    // CLAIM: R.Validate(NameM, 'n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        Man: Codeunit "XV Subs Man";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.NameM := 'pre';
        BindSubscription(Man);
        R.Validate(NameM, 'n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure PreName_Temp_V1()
    // CLAIM: R.Validate(Name, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Name := 'pre';
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/pre// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure PreVal_Temp_V1()
    // CLAIM: R.Validate(Name, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Val := 'b';
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/B/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/B/n//');
        Observer.Verify();
    end;

    [Test]
    procedure PreNameAux_Temp_V1()
    // CLAIM: R.Validate(Aux, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Aux := 'pre';
        R.Validate(Aux, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//pre | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure PreNameMan_Temp_V2()
    // CLAIM: R.Validate(NameM, 'n'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        Man: Codeunit "XV Subs Man";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.NameM := 'pre';
        BindSubscription(Man);
        R.Validate(NameM, 'n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Stored_NoView()
    // CLAIM: R.Validate(Name, 'n'); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Rec_Temp_NoView()
    // CLAIM: R.Validate(Name, 'n'); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Rec_V1()
    // CLAIM: R.Validate(Name, 'n'); table with TableType Temporary; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        TV1(R);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Own_V1()
    // CLAIM: R.ValidateOwn(); table with TableType Temporary; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        TV1(R);
        R.ValidateOwn();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 /// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 /// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 /// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 /// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_FRef_V1()
    // CLAIM: FR.Validate('n'); table with TableType Temporary; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
        RR: RecordRef;
        FR: FieldRef;
    begin
        TSeed(R);
        R.Get('A');
        TV1(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Name));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n/');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Trg_V1()
    // CLAIM: R.Validate(Trg, 'n'); table with TableType Temporary; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        TV1(R);
        R.Validate(Trg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n ## T [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Rec_V2()
    // CLAIM: R.Validate(Name, 'n'); table with TableType Temporary; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        TV2(R);
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Own_V2()
    // CLAIM: R.ValidateOwn(); table with TableType Temporary; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        TV2(R);
        R.ValidateOwn();
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 /// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 /// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 /// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 /// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_FRef_V2()
    // CLAIM: FR.Validate('n'); table with TableType Temporary; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
        RR: RecordRef;
        FR: FieldRef;
    begin
        TSeed(R);
        R.Get('A');
        TV2(R);
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(Name));
        FR.Validate('n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/n/');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Trg_V2()
    // CLAIM: R.Validate(Trg, 'n'); table with TableType Temporary; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        TV2(R);
        R.Validate(Trg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n ## T [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n');
        Observer.Verify();
    end;

    [Test]
    procedure TRow_Rec_NoView()
    // CLAIM: R.Validate(Name, 'n'); table with TableType Temporary; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV TRow";
    begin
        TSeed(R);
        R.Get('A');
        R.Validate(Name, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/ | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n/');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Trg_Stored_V1()
    // CLAIM: R.Validate(Trg, 'n'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Trg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## T Trg [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Trg_Stored_V2()
    // CLAIM: R.Validate(Trg, 'n'); stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Trg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## BX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## T Trg [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## TX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## A [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## AX [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Trg_Temp_V1()
    // CLAIM: R.Validate(Trg, 'n'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        R.Validate(Trg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## T Trg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Trg_Temp_V2()
    // CLAIM: R.Validate(Trg, 'n'); temporary variable of the stored table; start view key Val descending, marked only: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V2(R);
        R.Validate(Trg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## T Trg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/');
        Observer.Expect('after', '[Marked: Yes] k=Val asc=No mo=Yes mk=Yes n=1 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Edit_Write()
    // CLAIM: P.Name.SetValue('n'); TestPage "XV Edit"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Name.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n// ## BX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n// ## A [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n// ## AX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Edit_WriteAux()
    // CLAIM: P.Aux.SetValue('n'); TestPage "XV Edit"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Aux.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## BX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EB [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EBX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EA [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EAX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## A [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## AX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Edit_Action()
    // CLAIM: P.DoValidate.Invoke(); TestPage "XV Edit"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.DoValidate.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act// ## BX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act// ## A [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act// ## AX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act//');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Edit_ActionAux()
    // CLAIM: P.DoValidateAux.Invoke(); TestPage "XV Edit"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.DoValidateAux.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## BX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EB [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EBX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EA [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EAX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## A [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## AX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Edit_WriteTrg()
    // CLAIM: P.Trg.SetValue('n'); TestPage "XV Edit"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Trg.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## BX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## T Trg [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## TX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## A [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## AX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditTmp_Write()
    // CLAIM: P.Name.SetValue('n'); TestPage "XV Edit Tmp"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Tmp";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Name.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditTmp_WriteAux()
    // CLAIM: P.Aux.SetValue('n'); TestPage "XV Edit Tmp"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Tmp";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Aux.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditTmp_Action()
    // CLAIM: P.DoValidate.Invoke(); TestPage "XV Edit Tmp"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Tmp";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.DoValidate.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/act//');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditTmp_ActionAux()
    // CLAIM: P.DoValidateAux.Invoke(); TestPage "XV Edit Tmp"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Tmp";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.DoValidateAux.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//act');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditTmp_WriteTrg()
    // CLAIM: P.Trg.SetValue('n'); TestPage "XV Edit Tmp"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Tmp";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Trg.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## T Trg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditPlain_Write()
    // CLAIM: P.Name.SetValue('n'); TestPage "XV Edit Plain"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Plain";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Name.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/n//');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditPlain_WriteAux()
    // CLAIM: P.Aux.SetValue('n'); TestPage "XV Edit Plain"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Plain";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Aux.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//n');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditPlain_Action()
    // CLAIM: P.DoValidate.Invoke(); TestPage "XV Edit Plain"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Plain";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.DoValidate.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/act// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/act// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/act// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/act//');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditPlain_ActionAux()
    // CLAIM: P.DoValidateAux.Invoke(); TestPage "XV Edit Plain"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Plain";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.DoValidateAux.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//act');
        Observer.Verify();
    end;

    [Test]
    procedure Page_EditPlain_WriteTrg()
    // CLAIM: P.Trg.SetValue('n'); TestPage "XV Edit Plain"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit Plain";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenEdit();
        P.GoToKey('A');
        P.Trg.SetValue('n');
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/n/ ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/n/ ## T Trg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/n/ ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/n/ ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/n/ ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x/n/');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Edit_Man()
    // CLAIM: P.NameM.SetValue('n'); TestPage "XV Edit"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Edit";
        Row: Record "XV Row";
        Man: Codeunit "XV Subs Man";
    begin
        Seed(Row);
        BindSubscription(Man);
        P.OpenEdit();
        P.GoToKey('A');
        P.NameM.SetValue('n');
        UnbindSubscription(Man);
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x// ## BX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x// ## AX [] k=Val asc=No mo=No mk=No n=2 A/A/x// | [] k=Val asc=No mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLinkWrite')]
    procedure Page_Link_Write()
    // CLAIM: P.OpenLink.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLink.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkWrite(var P: TestPage "XV Link")
    begin
        P.GoToKey('A');
        P.Name.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkWriteAux')]
    procedure Page_Link_WriteAux()
    // CLAIM: P.OpenLink.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLink.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkWriteAux(var P: TestPage "XV Link")
    begin
        P.GoToKey('A');
        P.Aux.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkAction')]
    procedure Page_Link_Action()
    // CLAIM: P.OpenLink.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLink.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkAction(var P: TestPage "XV Link")
    begin
        P.GoToKey('A');
        P.DoValidate.Invoke();
    end;

    [Test]
    [HandlerFunctions('HLinkTmpWrite')]
    procedure Page_LinkTmp_Write()
    // CLAIM: P.OpenLinkTmp.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkTmp.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkTmpWrite(var P: TestPage "XV Link Tmp")
    begin
        P.GoToKey('A');
        P.Name.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkTmpWriteAux')]
    procedure Page_LinkTmp_WriteAux()
    // CLAIM: P.OpenLinkTmp.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkTmp.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkTmpWriteAux(var P: TestPage "XV Link Tmp")
    begin
        P.GoToKey('A');
        P.Aux.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkTmpAction')]
    procedure Page_LinkTmp_Action()
    // CLAIM: P.OpenLinkTmp.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkTmp.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/act//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkTmpAction(var P: TestPage "XV Link Tmp")
    begin
        P.GoToKey('A');
        P.DoValidate.Invoke();
    end;

    [Test]
    [HandlerFunctions('HLinkViewWrite')]
    procedure Page_LinkView_Write()
    // CLAIM: P.OpenLinkView.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkView.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n// ## BX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n// ## A [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n// ## AX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkViewWrite(var P: TestPage "XV Edit")
    begin
        P.GoToKey('A');
        P.Name.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkViewWriteAux')]
    procedure Page_LinkView_WriteAux()
    // CLAIM: P.OpenLinkView.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkView.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## BX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EB [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EBX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EA [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EAX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## A [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## AX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkViewWriteAux(var P: TestPage "XV Edit")
    begin
        P.GoToKey('A');
        P.Aux.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkViewAction')]
    procedure Page_LinkView_Action()
    // CLAIM: P.OpenLinkView.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkView.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act// ## BX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act// ## A [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act// ## AX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkViewAction(var P: TestPage "XV Edit")
    begin
        P.GoToKey('A');
        P.DoValidate.Invoke();
    end;

    [Test]
    [HandlerFunctions('HLinkViewTmpWrite')]
    procedure Page_LinkViewTmp_Write()
    // CLAIM: P.OpenLinkViewTmp.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkViewTmp.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/n//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkViewTmpWrite(var P: TestPage "XV Edit Tmp")
    begin
        P.GoToKey('A');
        P.Name.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkViewTmpWriteAux')]
    procedure Page_LinkViewTmp_WriteAux()
    // CLAIM: P.OpenLinkViewTmp.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkViewTmp.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EB [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EBX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EA [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## EAX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//n');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkViewTmpWriteAux(var P: TestPage "XV Edit Tmp")
    begin
        P.GoToKey('A');
        P.Aux.SetValue('n');
    end;

    [Test]
    [HandlerFunctions('HLinkViewTmpAction')]
    procedure Page_LinkViewTmp_Action()
    // CLAIM: P.OpenLinkViewTmp.Invoke(); TestPage "XV Parent"; no start view call: the view and values each reader sees in xRec and Rec
    var
        P: TestPage "XV Parent";
        Row: Record "XV Row";
    begin
        Seed(Row);
        P.OpenView();
        P.GoToKey('A');
        P.OpenLinkViewTmp.Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/act//');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HLinkViewTmpAction(var P: TestPage "XV Edit Tmp")
    begin
        P.GoToKey('A');
        P.DoValidate.Invoke();
    end;

    [Test]
    procedure Num_Stored()
    // CLAIM: R.Validate(Num, 2.5); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Num');
        R.Get('A');
        V1(R);
        R.Validate(Num, 2.5);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5');
        Observer.Verify();
    end;

    [Test]
    procedure Num_Temp()
    // CLAIM: R.Validate(Num, 2.5); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Num');
        R.Get('A');
        V1(R);
        R.Validate(Num, 2.5);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=2.5');
        Observer.Verify();
    end;

    [Test]
    procedure NumT_Stored()
    // CLAIM: R.Validate(NumT, 2.5); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('NumT');
        R.Get('A');
        V1(R);
        R.Validate(NumT, 2.5);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## T NumT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5');
        Observer.Verify();
    end;

    [Test]
    procedure NumT_Temp()
    // CLAIM: R.Validate(NumT, 2.5); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('NumT');
        R.Get('A');
        V1(R);
        R.Validate(NumT, 2.5);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## T NumT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// NumT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// NumT=2.5');
        Observer.Verify();
    end;

    [Test]
    procedure Dt_Stored()
    // CLAIM: R.Validate(Dt, 20260202D); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Dt');
        R.Get('A');
        V1(R);
        R.Validate(Dt, 20260202D);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26');
        Observer.Verify();
    end;

    [Test]
    procedure Dt_Temp()
    // CLAIM: R.Validate(Dt, 20260202D); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Dt');
        R.Get('A');
        V1(R);
        R.Validate(Dt, 20260202D);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Dt=01/01/25 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Dt=02/02/26');
        Observer.Verify();
    end;

    [Test]
    procedure DtT_Stored()
    // CLAIM: R.Validate(DtT, 20260202D); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('DtT');
        R.Get('A');
        V1(R);
        R.Validate(DtT, 20260202D);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## T DtT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26');
        Observer.Verify();
    end;

    [Test]
    procedure DtT_Temp()
    // CLAIM: R.Validate(DtT, 20260202D); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('DtT');
        R.Get('A');
        V1(R);
        R.Validate(DtT, 20260202D);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## T DtT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// DtT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// DtT=02/02/26');
        Observer.Verify();
    end;

    [Test]
    procedure Flag_Stored()
    // CLAIM: R.Validate(Flag, true); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Flag');
        R.Get('A');
        V1(R);
        R.Validate(Flag, true);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Flag_Temp()
    // CLAIM: R.Validate(Flag, true); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Flag');
        R.Get('A');
        V1(R);
        R.Validate(Flag, true);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Flag=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Flag=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FlagT_Stored()
    // CLAIM: R.Validate(FlagT, true); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('FlagT');
        R.Get('A');
        V1(R);
        R.Validate(FlagT, true);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## T FlagT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FlagT_Temp()
    // CLAIM: R.Validate(FlagT, true); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('FlagT');
        R.Get('A');
        V1(R);
        R.Validate(FlagT, true);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## T FlagT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FlagT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FlagT=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Opt_Stored()
    // CLAIM: R.Validate(Opt, R.Opt::B); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Opt');
        R.Get('A');
        V1(R);
        R.Validate(Opt, R.Opt::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B');
        Observer.Verify();
    end;

    [Test]
    procedure Opt_Temp()
    // CLAIM: R.Validate(Opt, R.Opt::B); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Opt');
        R.Get('A');
        V1(R);
        R.Validate(Opt, R.Opt::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Opt=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Opt=B');
        Observer.Verify();
    end;

    [Test]
    procedure OptT_Stored()
    // CLAIM: R.Validate(OptT, R.OptT::B); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('OptT');
        R.Get('A');
        V1(R);
        R.Validate(OptT, R.OptT::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## T OptT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B');
        Observer.Verify();
    end;

    [Test]
    procedure OptT_Temp()
    // CLAIM: R.Validate(OptT, R.OptT::B); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('OptT');
        R.Get('A');
        V1(R);
        R.Validate(OptT, R.OptT::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## T OptT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// OptT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// OptT=B');
        Observer.Verify();
    end;

    [Test]
    procedure En_Stored()
    // CLAIM: R.Validate(En, "XV Mode"::B); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('En');
        R.Get('A');
        V1(R);
        R.Validate(En, "XV Mode"::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B');
        Observer.Verify();
    end;

    [Test]
    procedure En_Temp()
    // CLAIM: R.Validate(En, "XV Mode"::B); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('En');
        R.Get('A');
        V1(R);
        R.Validate(En, "XV Mode"::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// En=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// En=B');
        Observer.Verify();
    end;

    [Test]
    procedure EnT_Stored()
    // CLAIM: R.Validate(EnT, "XV Mode"::B); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('EnT');
        R.Get('A');
        V1(R);
        R.Validate(EnT, "XV Mode"::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## T EnT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B');
        Observer.Verify();
    end;

    [Test]
    procedure EnT_Temp()
    // CLAIM: R.Validate(EnT, "XV Mode"::B); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('EnT');
        R.Get('A');
        V1(R);
        R.Validate(EnT, "XV Mode"::B);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## T EnT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// EnT=A | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// EnT=B');
        Observer.Verify();
    end;

    [Test]
    procedure Gid_Stored()
    // CLAIM: R.Validate(Gid, G); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        G: Guid;
    begin
        Seed(R);
        Log.SetFld('Gid');
        R.Get('A');
        V1(R);
        Evaluate(G, '{22222222-2222-2222-2222-222222222222}');
        R.Validate(Gid, G);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222');
        Observer.Verify();
    end;

    [Test]
    procedure Gid_Temp()
    // CLAIM: R.Validate(Gid, G); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        G: Guid;
    begin
        Seed(R);
        Log.SetFld('Gid');
        R.Get('A');
        V1(R);
        Evaluate(G, '{22222222-2222-2222-2222-222222222222}');
        R.Validate(Gid, G);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Gid=1111 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Gid=2222');
        Observer.Verify();
    end;

    [Test]
    procedure GidT_Stored()
    // CLAIM: R.Validate(GidT, G); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
        G: Guid;
    begin
        Seed(R);
        Log.SetFld('GidT');
        R.Get('A');
        V1(R);
        Evaluate(G, '{22222222-2222-2222-2222-222222222222}');
        R.Validate(GidT, G);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## T GidT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222');
        Observer.Verify();
    end;

    [Test]
    procedure GidT_Temp()
    // CLAIM: R.Validate(GidT, G); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
        G: Guid;
    begin
        Seed(R);
        Log.SetFld('GidT');
        R.Get('A');
        V1(R);
        Evaluate(G, '{22222222-2222-2222-2222-222222222222}');
        R.Validate(GidT, G);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## T GidT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// GidT=0000 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// GidT=2222');
        Observer.Verify();
    end;

    [Test]
    procedure Bl_Stored()
    // CLAIM: R.Validate(Bl); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Bl');
        R.Get('A');
        V1(R);
        R.Validate(Bl);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Bl_Temp()
    // CLAIM: R.Validate(Bl); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Bl');
        R.Get('A');
        V1(R);
        R.Validate(Bl);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Bl=Yes | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Bl=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure BlT_Stored()
    // CLAIM: R.Validate(BlT); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('BlT');
        R.Get('A');
        V1(R);
        R.Validate(BlT);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## T BlT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No');
        Observer.Verify();
    end;

    [Test]
    procedure BlT_Temp()
    // CLAIM: R.Validate(BlT); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('BlT');
        R.Get('A');
        V1(R);
        R.Validate(BlT);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## T BlT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// BlT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// BlT=No');
        Observer.Verify();
    end;

    [Test]
    procedure Md_Stored()
    // CLAIM: R.Validate(Md); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Md');
        R.Get('A');
        V1(R);
        R.Validate(Md);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No');
        Observer.Verify();
    end;

    [Test]
    procedure Md_Temp()
    // CLAIM: R.Validate(Md); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Md');
        R.Get('A');
        V1(R);
        R.Validate(Md);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Md=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Md=No');
        Observer.Verify();
    end;

    [Test]
    procedure MdT_Stored()
    // CLAIM: R.Validate(MdT); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('MdT');
        R.Get('A');
        V1(R);
        R.Validate(MdT);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## T MdT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No');
        Observer.Verify();
    end;

    [Test]
    procedure MdT_Temp()
    // CLAIM: R.Validate(MdT); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('MdT');
        R.Get('A');
        V1(R);
        R.Validate(MdT);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## T MdT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// MdT=No | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// MdT=No');
        Observer.Verify();
    end;

    [Test]
    procedure FF_Stored()
    // CLAIM: R.Validate(FF, 'x'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('FF');
        R.Get('A');
        V1(R);
        R.Validate(FF, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF=');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF=');
        Observer.Verify();
    end;

    [Test]
    procedure FF_Temp()
    // CLAIM: R.Validate(FF, 'x'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('FF');
        R.Get('A');
        V1(R);
        R.Validate(FF, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF= ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FF= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF=');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FF=');
        Observer.Verify();
    end;

    [Test]
    procedure FFT_Stored()
    // CLAIM: R.Validate(FFT, 'x'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('FFT');
        R.Get('A');
        V1(R);
        R.Validate(FFT, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## T FFT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT=');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT=');
        Observer.Verify();
    end;

    [Test]
    procedure FFT_Temp()
    // CLAIM: R.Validate(FFT, 'x'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('FFT');
        R.Get('A');
        V1(R);
        R.Validate(FFT, 'x');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## T FFT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT= ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// FFT= | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT=');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// FFT=');
        Observer.Verify();
    end;

    [Test]
    procedure Cnt_Stored()
    // CLAIM: R.Validate(Cnt, 5); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Cnt');
        R.Get('A');
        V1(R);
        asserterror R.Validate(Cnt, 5);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the Cnt FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5');
        Observer.Verify();
    end;

    [Test]
    procedure Cnt_Temp()
    // CLAIM: R.Validate(Cnt, 5); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Cnt');
        R.Get('A');
        V1(R);
        asserterror R.Validate(Cnt, 5);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the Cnt FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=5');
        Observer.Verify();
    end;

    [Test]
    procedure CntT_Stored()
    // CLAIM: R.Validate(CntT, 5); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('CntT');
        R.Get('A');
        V1(R);
        asserterror R.Validate(CntT, 5);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the CntT FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## T CntT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5');
        Observer.Verify();
    end;

    [Test]
    procedure CntT_Temp()
    // CLAIM: R.Validate(CntT, 5); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('CntT');
        R.Get('A');
        V1(R);
        asserterror R.Validate(CntT, 5);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the CntT FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## T CntT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=5');
        Observer.Verify();
    end;

    [Test]
    procedure CntOne_Stored()
    // CLAIM: R.Validate(Cnt); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Cnt');
        R.Get('A');
        V1(R);
        asserterror R.Validate(Cnt);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the Cnt FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure CntOne_Temp()
    // CLAIM: R.Validate(Cnt); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Cnt');
        R.Get('A');
        V1(R);
        asserterror R.Validate(Cnt);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the Cnt FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Cnt=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure CntTOne_Stored()
    // CLAIM: R.Validate(CntT); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('CntT');
        R.Get('A');
        V1(R);
        asserterror R.Validate(CntT);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the CntT FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## T CntT [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0');
        Observer.Verify();
    end;

    [Test]
    procedure CntTOne_Temp()
    // CLAIM: R.Validate(CntT); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('CntT');
        R.Get('A');
        V1(R);
        asserterror R.Validate(CntT);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Take());
        Observer.Expect('err|text', 'The type of the CntT FlowField in the XV Row table must be Decimal.');
        Observer.Expect('err|code', 'FlowFieldValidation');
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## T CntT [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// CntT=0 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// CntT=0');
        Observer.Verify();
    end;

    [Test]
    procedure NumOne_Stored()
    // CLAIM: R.Validate(Num); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('Num');
        R.Get('A');
        V1(R);
        R.Validate(Num);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5');
        Observer.Verify();
    end;

    [Test]
    procedure NumOne_Temp()
    // CLAIM: R.Validate(Num); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('Num');
        R.Get('A');
        V1(R);
        R.Validate(Num);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5 ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// Num=1.5 | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// Num=1.5');
        Observer.Verify();
    end;

    [Test]
    procedure NameOne_Stored()
    // CLAIM: R.Validate(Name); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        Log.SetFld('');
        R.Get('A');
        V1(R);
        R.Validate(Name);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## AX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure NameOne_Temp()
    // CLAIM: R.Validate(Name); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        Log.SetFld('');
        R.Get('A');
        V1(R);
        R.Validate(Name);
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## BX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## AX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_B_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', ''); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('range', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Expect('after', '[Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_B_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('key', ''); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('key', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## B2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## T Chg [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## TX [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A1in [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2X [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_B_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('mark', ''); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('mark', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## B2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## T Chg [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## TX [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A1in [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_A_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'range'); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('', 'range');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Expect('after', '[Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_A_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'key'); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2X [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Val asc=No mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Val asc=No mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_A_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'mark'); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('', 'mark');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_None_BA_rangekey()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', 'key'); stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('range', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// ## A2X [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x//');
        Observer.Expect('after', '[Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_B_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', ''); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('range', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Expect('after', '[Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_B_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('key', ''); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('key', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## B2 [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## T Chg [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## TX [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A1in [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A1out [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A2 [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A2X [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_B_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('mark', ''); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('mark', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## B2 [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## T Chg [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## TX [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A1in [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A1out [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2X [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_A_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'range'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'range');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B2 [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Expect('after', '[Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_A_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'key'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B2 [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1out [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A2 [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// ## A2X [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x// | [Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Val asc=No mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_A_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'mark'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'mark');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B2 [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1out [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2X [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Expect('after', '[Marked: Yes, Val: A] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_B_reset()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('reset', ''); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('reset', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_A_reset()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'reset'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'reset');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B2 [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Stored_V1_BA_rangekey()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', 'key'); stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row";
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('range', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// ## A2X [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x//');
        Observer.Expect('after', '[Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_B_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', ''); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('range', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_B_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('key', ''); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('key', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## B2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_B_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('mark', ''); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('mark', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## B2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_A_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'range'); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('', 'range');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_A_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'key'); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_A_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'mark'); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('', 'mark');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_None_BA_rangekey()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', 'key'); temporary variable of the stored table; no start view call: the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        Log.SetModes('range', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2X [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Expect('after', '[] k=Code asc=Yes mo=No mk=No n=3 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_B_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', ''); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('range', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_B_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('key', ''); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('key', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## B2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_B_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('mark', ''); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('mark', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## B2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_A_range()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'range'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'range');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_A_key()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'key'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [] k=Val asc=No mo=No mk=No n=3 A/A/x// ## A2 [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [] k=Val asc=No mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_A_mark()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'mark'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'mark');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// ## A2 [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [Marked: Yes] k=Code asc=Yes mo=Yes mk=Yes n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_B_reset()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('reset', ''); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('reset', '');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_A_reset()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('', 'reset'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('', 'reset');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A1out [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## A2 [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

    [Test]
    procedure Chg_Temp_V1_BA_rangekey()
    // CLAIM: R.Validate(Chg, 'n') with Log.SetModes('range', 'key'); temporary variable of the stored table; start view SetRange(Val): the view and values each reader sees in xRec and Rec
    var
        R: Record "XV Row" temporary;
    begin
        Seed(R);
        R.Get('A');
        V1(R);
        Log.SetModes('range', 'key');
        R.Validate(Chg, 'n');
        Observer.Observe('log', Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log', 'B1in [] k=Code asc=Yes mo=No mk=No n=3 A/A/x// ## B1out [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## B2 [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## T Chg [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## TX [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A1in [Val: B] k=Code asc=Yes mo=No mk=No n=1 A/A/x// ## A1out [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// ## A2 [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x// ## A2X [Val: B] k=Val asc=No mo=No mk=No n=1 A/A/x// | [Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Expect('after', '[Val: A] k=Code asc=Yes mo=No mk=No n=2 A/A/x//');
        Observer.Verify();
    end;

}
