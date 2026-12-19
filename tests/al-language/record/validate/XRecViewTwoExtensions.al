// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 95007..95017
// local object: the xRec of a Validate on a field that has one, two or three table extension validate triggers
// Probe (al-runner issue 6924, runner PR 10963): table extensions E1, E2, E3 of one table (stored table, temporary table, and a temporary variable of the stored table) with OnBeforeValidate, OnAfterValidate or both on one field,
//  the field with and without a base OnValidate. Every trigger, every OnBefore and OnAfter subscriber (by var) and the table procedure the subscriber calls log the view (filters, current key,
//  order, marked only, mark, count) and the values of xRec and Rec. Start views: SetRange(Val) and SetCurrentKey+Ascending(false)+Mark+MarkedOnly. Chg* cells: one reader changes the view of xRec
//  (SetRange, Reset, SetCurrentKey with Ascending(false), Mark with MarkedOnly) before or after the validate; the later readers log it again.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines. With one, two or three extension triggers of either kind, every
//  reader of one Validate (every extension trigger, the base trigger, the subscribers, the table procedure) gets the one xRec: stored: the view of the record variable; temporary variable and temporary
//  table: the default view (no filter, primary key, ascending, no marks, all rows) while Rec keeps its view. A view change made by one reader is seen by every later reader of the same Validate;
//  on a stored record Rec shares it, on a temporary record Rec keeps its own view.
// Not measured: a second app with its own table extension, extension order across apps, other field types (see XRecViewTwoExtensionsFieldTypes.al), extension-added fields (every cell uses a base field), Validate of an extension trigger field from a page, extension order inside one app (the extensions E1, E2, E3 differ in object id, name and file order together).
// BC versions: 27, 28, 29

codeunit 95007 "XE Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        ModeB: Text;
        ModeA: Text;
        Fld: Integer;

    procedure SetFld(F: Integer)
    begin
        Fld := F;
    end;

    procedure GetFld(): Integer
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

table 95008 "XE Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(10; F1; Text[30]) { }
        field(11; F2; Text[30]) { }
        field(12; F3; Text[30]) { }
        field(13; F4; Text[30]) { }
        field(14; F5; Text[30]) { }
        field(15; F6; Text[30]) { }
        field(16; F7; Text[30]) { }
        field(17; F8; Text[30]) { }
        field(18; F9; Text[30]) { trigger OnValidate() begin L.Put('T ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(19; F10; Text[30]) { }
        field(20; C1; Text[30]) { trigger OnValidate() begin L.Put('T ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XE Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name + Extra());
    end;

    procedure Extra(): Text
    begin
        case L.GetFld() of
            10:
                exit(' F1=' + F1);
            11:
                exit(' F2=' + F2);
            12:
                exit(' F3=' + F3);
            13:
                exit(' F4=' + F4);
            14:
                exit(' F5=' + F5);
            15:
                exit(' F6=' + F6);
            16:
                exit(' F7=' + F7);
            17:
                exit(' F8=' + F8);
            18:
                exit(' F9=' + F9);
            19:
                exit(' F10=' + F10);
            20:
                exit(' C1=' + C1);
        end;
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure Chg(Mode: Text)
    begin
        case Mode of
            'range':
                SetRange(Val, 'b');
            'key':
                begin
                    SetCurrentKey(Val);
                    Ascending(false);
                end;
            'mark':
                begin
                    Mark(true);
                    MarkedOnly(true);
                end;
            'reset':
                Reset();
        end;
    end;
}

table 95009 "XE TRow"
{
    TableType = Temporary;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(10; F1; Text[30]) { }
        field(11; F2; Text[30]) { }
        field(12; F3; Text[30]) { }
        field(13; F4; Text[30]) { }
        field(14; F5; Text[30]) { }
        field(15; F6; Text[30]) { }
        field(16; F7; Text[30]) { }
        field(17; F8; Text[30]) { }
        field(18; F9; Text[30]) { trigger OnValidate() begin L.Put('T ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
        field(19; F10; Text[30]) { }
        field(20; C1; Text[30]) { trigger OnValidate() begin L.Put('T ' + xRec.Snap() + ' | ' + Snap()); ReadX('TX'); end; }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XE Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + "Code" + '/' + Val + '/' + Name + Extra());
    end;

    procedure Extra(): Text
    begin
        case L.GetFld() of
            10:
                exit(' F1=' + F1);
            11:
                exit(' F2=' + F2);
            12:
                exit(' F3=' + F3);
            13:
                exit(' F4=' + F4);
            14:
                exit(' F5=' + F5);
            15:
                exit(' F6=' + F6);
            16:
                exit(' F7=' + F7);
            17:
                exit(' F8=' + F8);
            18:
                exit(' F9=' + F9);
            19:
                exit(' F10=' + F10);
            20:
                exit(' C1=' + C1);
        end;
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;

    procedure Chg(Mode: Text)
    begin
        case Mode of
            'range':
                SetRange(Val, 'b');
            'key':
                begin
                    SetCurrentKey(Val);
                    Ascending(false);
                end;
            'mark':
                begin
                    Mark(true);
                    MarkedOnly(true);
                end;
            'reset':
                Reset();
        end;
    end;
}

tableextension 95010 "XE Row E1" extends "XE Row"
{
    fields
    {
        modify(F1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F2)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
        }
        modify(F3)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
        }
        modify(F4)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F5)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F6)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F7)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F8)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
        }
        modify(F9)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F10)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(C1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
                xRec.Chg(L.GetModeB());
                L.Put('E1B out ' + xRec.Snap() + ' | ' + Snap());
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
                xRec.Chg(L.GetModeA());
                L.Put('E1A out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
    }

    var
        L: Codeunit "XE Log";
}

tableextension 95011 "XE Row E2" extends "XE Row"
{
    fields
    {
        modify(F2)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
        }
        modify(F3)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
        }
        modify(F4)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F5)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F6)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F7)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F8)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F9)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F10)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
        }
        modify(C1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
    }

    var
        L: Codeunit "XE Log";
}

tableextension 95012 "XE Row E3" extends "XE Row"
{
    fields
    {
        modify(F3)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E3B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3BX');
            end;
        }
        modify(F5)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E3A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3AX');
            end;
        }
        modify(F7)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E3B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E3A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3AX');
            end;
        }
        modify(C1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E3B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E3A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3AX');
            end;
        }
    }

    var
        L: Codeunit "XE Log";
}

tableextension 95013 "XE TRow E1" extends "XE TRow"
{
    fields
    {
        modify(F1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F2)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
        }
        modify(F3)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
        }
        modify(F4)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F5)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F6)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F7)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F8)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
        }
        modify(F9)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(F10)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
            end;
        }
        modify(C1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E1B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1BX');
                xRec.Chg(L.GetModeB());
                L.Put('E1B out ' + xRec.Snap() + ' | ' + Snap());
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E1A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E1AX');
                xRec.Chg(L.GetModeA());
                L.Put('E1A out ' + xRec.Snap() + ' | ' + Snap());
            end;
        }
    }

    var
        L: Codeunit "XE Log";
}

tableextension 95014 "XE TRow E2" extends "XE TRow"
{
    fields
    {
        modify(F2)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
        }
        modify(F3)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
        }
        modify(F4)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F5)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F6)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F7)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F8)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F9)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
        modify(F10)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
        }
        modify(C1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E2B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E2A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E2AX');
            end;
        }
    }

    var
        L: Codeunit "XE Log";
}

tableextension 95015 "XE TRow E3" extends "XE TRow"
{
    fields
    {
        modify(F3)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E3B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3BX');
            end;
        }
        modify(F5)
        {
            trigger OnAfterValidate()
            begin
                L.Put('E3A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3AX');
            end;
        }
        modify(F7)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E3B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E3A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3AX');
            end;
        }
        modify(C1)
        {
            trigger OnBeforeValidate()
            begin
                L.Put('E3B ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3BX');
            end;
            trigger OnAfterValidate()
            begin
                L.Put('E3A ' + xRec.Snap() + ' | ' + Snap());
                ReadX('E3AX');
            end;
        }
    }

    var
        L: Codeunit "XE Log";
}

codeunit 95016 "XE Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F1', false, false)]
    local procedure BRowF1(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F1', false, false)]
    local procedure ARowF1(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F2', false, false)]
    local procedure BRowF2(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F2', false, false)]
    local procedure ARowF2(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F3', false, false)]
    local procedure BRowF3(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F3', false, false)]
    local procedure ARowF3(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F4', false, false)]
    local procedure BRowF4(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F4', false, false)]
    local procedure ARowF4(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F5', false, false)]
    local procedure BRowF5(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F5', false, false)]
    local procedure ARowF5(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F6', false, false)]
    local procedure BRowF6(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F6', false, false)]
    local procedure ARowF6(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F7', false, false)]
    local procedure BRowF7(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F7', false, false)]
    local procedure ARowF7(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F8', false, false)]
    local procedure BRowF8(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F8', false, false)]
    local procedure ARowF8(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F9', false, false)]
    local procedure BRowF9(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F9', false, false)]
    local procedure ARowF9(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'F10', false, false)]
    local procedure BRowF10(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'F10', false, false)]
    local procedure ARowF10(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnBeforeValidateEvent', 'C1', false, false)]
    local procedure BRowC1(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE Row", 'OnAfterValidateEvent', 'C1', false, false)]
    local procedure ARowC1(var Rec: Record "XE Row"; var xRec: Record "XE Row"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F1', false, false)]
    local procedure BTRowF1(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F1', false, false)]
    local procedure ATRowF1(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F2', false, false)]
    local procedure BTRowF2(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F2', false, false)]
    local procedure ATRowF2(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F3', false, false)]
    local procedure BTRowF3(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F3', false, false)]
    local procedure ATRowF3(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F4', false, false)]
    local procedure BTRowF4(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F4', false, false)]
    local procedure ATRowF4(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F5', false, false)]
    local procedure BTRowF5(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F5', false, false)]
    local procedure ATRowF5(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F6', false, false)]
    local procedure BTRowF6(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F6', false, false)]
    local procedure ATRowF6(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F7', false, false)]
    local procedure BTRowF7(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F7', false, false)]
    local procedure ATRowF7(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F8', false, false)]
    local procedure BTRowF8(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F8', false, false)]
    local procedure ATRowF8(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F9', false, false)]
    local procedure BTRowF9(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F9', false, false)]
    local procedure ATRowF9(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'F10', false, false)]
    local procedure BTRowF10(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'F10', false, false)]
    local procedure ATRowF10(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnBeforeValidateEvent', 'C1', false, false)]
    local procedure BTRowC1(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('B ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('BX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XE TRow", 'OnAfterValidateEvent', 'C1', false, false)]
    local procedure ATRowC1(var Rec: Record "XE TRow"; var xRec: Record "XE TRow"; CurrFieldNo: Integer)
    var
        L: Codeunit "XE Log";
    begin
        L.Put('A ' + xRec.Snap() + ' | ' + Rec.Snap());
        Rec.ReadX('AX');
    end;
}

codeunit 95017 "XE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XE Log";

    local procedure ObserveLog(Text: Text)
    var
        Piece: Text;
        Line: Text;
        Part: Integer;
        Pos: Integer;
    begin
        // pieces of at most about 1000 characters, cut between log lines, so that every piece is asserted
        while Text <> '' do begin
            Pos := StrPos(Text, ' ## ');
            if Pos = 0 then begin
                Line := Text;
                Text := '';
            end else begin
                Line := CopyStr(Text, 1, Pos - 1);
                Text := CopyStr(Text, Pos + 4);
            end;
            if (Piece <> '') and (StrLen(Piece) + StrLen(Line) > 1000) then begin
                Part += 1;
                Observer.Observe('log' + Format(Part), Piece);
                Piece := '';
            end;
            if Piece <> '' then
                Piece += ' ## ';
            Piece += Line;
        end;
        Part += 1;
        Observer.Observe('log' + Format(Part), Piece);
    end;

    local procedure SeedRow(var R: Record "XE Row")
    begin
        R.Reset();
        R.DeleteAll();
        AddRow(R, 'A', 'a');
        AddRow(R, 'B', 'b');
        AddRow(R, 'C', 'a');
        Log.SetModes('', '');
        Log.SetFld(0);
        Log.Take();
    end;

    local procedure AddRow(var R: Record "XE Row"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    local procedure V1Row(var R: Record "XE Row")
    begin
        R.SetRange(Val, 'a');
    end;

    local procedure V2Row(var R: Record "XE Row")
    begin
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
    end;

    local procedure SeedTRow(var R: Record "XE TRow")
    begin
        R.Reset();
        R.DeleteAll();
        AddTRow(R, 'A', 'a');
        AddTRow(R, 'B', 'b');
        AddTRow(R, 'C', 'a');
        Log.SetModes('', '');
        Log.SetFld(0);
        Log.Take();
    end;

    local procedure AddTRow(var R: Record "XE TRow"; C: Code[20]; V: Code[20])
    begin
        R.Init();
        R."Code" := C;
        R.Val := V;
        R.Name := 'x';
        R.Insert();
    end;

    local procedure V1TRow(var R: Record "XE TRow")
    begin
        R.SetRange(Val, 'a');
    end;

    local procedure V2TRow(var R: Record "XE TRow")
    begin
        R.SetCurrentKey(Val);
        R.Ascending(false);
        R.Mark(true);
        R.MarkedOnly(true);
    end;

    [Test]
    procedure Ext_Stored_F1_1()
    // CLAIM: Validate of F1 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(10);
        Log.SetModes('', '');
        R.Validate(F1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## BX [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1B [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1BX [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1A [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1AX [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## A [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## AX [Val: A]Code|YNN|2|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F1_2()
    // CLAIM: Validate of F1 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(10);
        Log.SetModes('', '');
        R.Validate(F1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## A [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F2_1()
    // CLAIM: Validate of F2 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(11);
        Log.SetModes('', '');
        R.Validate(F2, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## BX [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E1B [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E1BX [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E2B [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E2BX [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## A [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## AX [Val: A]Code|YNN|2|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F2=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F2_2()
    // CLAIM: Validate of F2 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(11);
        Log.SetModes('', '');
        R.Validate(F2, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## A [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F2=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F3_1()
    // CLAIM: Validate of F3 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(12);
        Log.SetModes('', '');
        R.Validate(F3, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## BX [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E1B [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E1BX [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E2B [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E2BX [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E3B [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E3BX [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## A [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## AX [Val: A]Code|YNN|2|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F3=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F3_2()
    // CLAIM: Validate of F3 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(12);
        Log.SetModes('', '');
        R.Validate(F3, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## A [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F3=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F4_1()
    // CLAIM: Validate of F4 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(13);
        Log.SetModes('', '');
        R.Validate(F4, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## BX [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E1A [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E1AX [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E2A [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E2AX [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## A [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## AX [Val: A]Code|YNN|2|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F4=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F4_2()
    // CLAIM: Validate of F4 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(13);
        Log.SetModes('', '');
        R.Validate(F4, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## A [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F4=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F5_1()
    // CLAIM: Validate of F5 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(14);
        Log.SetModes('', '');
        R.Validate(F5, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## BX [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E1A [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E1AX [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E2A [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E2AX [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E3A [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E3AX [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## A [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## AX [Val: A]Code|YNN|2|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F5=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F5_2()
    // CLAIM: Validate of F5 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(14);
        Log.SetModes('', '');
        R.Validate(F5, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E3AX [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## A [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F5=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F6_1()
    // CLAIM: Validate of F6 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(15);
        Log.SetModes('', '');
        R.Validate(F6, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## BX [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1B [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1BX [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2B [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2BX [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1A [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1AX [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2A [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2AX [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## A [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## AX [Val: A]Code|YNN|2|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F6=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F6_2()
    // CLAIM: Validate of F6 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(15);
        Log.SetModes('', '');
        R.Validate(F6, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## A [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F6=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F7_1()
    // CLAIM: Validate of F7 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(16);
        Log.SetModes('', '');
        R.Validate(F7, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## BX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1B [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1BX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2B [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2BX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3B [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3BX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1A [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1AX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2A [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2AX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3A [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3AX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Expect('log2', 'A [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## AX [Val: A]Code|YNN|2|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F7_2()
    // CLAIM: Validate of F7 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(16);
        Log.SetModes('', '');
        R.Validate(F7, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Expect('log2', 'E3AX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## A [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F8_1()
    // CLAIM: Validate of F8 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(17);
        Log.SetModes('', '');
        R.Validate(F8, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## BX [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E1B [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E1BX [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E2A [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E2AX [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## A [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## AX [Val: A]Code|YNN|2|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F8=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F8_2()
    // CLAIM: Validate of F8 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(17);
        Log.SetModes('', '');
        R.Validate(F8, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## A [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F8=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F9_1()
    // CLAIM: Validate of F9 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(18);
        Log.SetModes('', '');
        R.Validate(F9, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## BX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1B [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1BX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2B [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2BX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## T [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## TX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1A [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1AX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2A [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2AX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## A [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## AX [Val: A]Code|YNN|2|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F9=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F9_2()
    // CLAIM: Validate of F9 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(18);
        Log.SetModes('', '');
        R.Validate(F9, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## T [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## TX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## A [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Expect('log2', 'AX [Marked: Yes]Val|NYY|1|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F10_1()
    // CLAIM: Validate of F10 with the extension validate triggers of that field; stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(19);
        Log.SetModes('', '');
        R.Validate(F10, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## BX [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E2B [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E2BX [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E1A [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E1AX [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## A [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## AX [Val: A]Code|YNN|2|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F10=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Stored_F10_2()
    // CLAIM: Validate of F10 with the extension validate triggers of that field; stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(19);
        Log.SetModes('', '');
        R.Validate(F10, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## BX [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## A [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## AX [Marked: Yes]Val|NYY|1|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F10=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F1_1()
    // CLAIM: Validate of F1 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(10);
        Log.SetModes('', '');
        R.Validate(F1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## BX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1B []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1BX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1A []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1AX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## A []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## AX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F1_2()
    // CLAIM: Validate of F1 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(10);
        Log.SetModes('', '');
        R.Validate(F1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## BX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1B []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1BX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1A []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1AX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## A []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## AX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F2_1()
    // CLAIM: Validate of F2 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(11);
        Log.SetModes('', '');
        R.Validate(F2, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## BX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E1B []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E1BX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E2B []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E2BX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## A []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## AX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F2=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F2_2()
    // CLAIM: Validate of F2 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(11);
        Log.SetModes('', '');
        R.Validate(F2, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## BX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E1B []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E1BX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E2B []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E2BX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## A []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## AX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F2=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F3_1()
    // CLAIM: Validate of F3 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(12);
        Log.SetModes('', '');
        R.Validate(F3, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E1B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E1BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E2B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E2BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E3B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E3BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## A []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## AX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F3=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F3_2()
    // CLAIM: Validate of F3 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(12);
        Log.SetModes('', '');
        R.Validate(F3, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E1B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E1BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E2B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E2BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E3B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E3BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## A []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## AX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F3=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F4_1()
    // CLAIM: Validate of F4 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(13);
        Log.SetModes('', '');
        R.Validate(F4, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## BX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E1A []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E1AX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E2A []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E2AX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## A []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## AX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F4=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F4_2()
    // CLAIM: Validate of F4 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(13);
        Log.SetModes('', '');
        R.Validate(F4, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## BX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E1A []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E1AX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E2A []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E2AX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## A []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## AX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F4=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F5_1()
    // CLAIM: Validate of F5 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(14);
        Log.SetModes('', '');
        R.Validate(F5, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## BX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E1A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E1AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E2A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E2AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E3A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E3AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F5=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F5_2()
    // CLAIM: Validate of F5 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(14);
        Log.SetModes('', '');
        R.Validate(F5, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## BX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E1A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E1AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E2A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E2AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E3A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E3AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F5=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F6_1()
    // CLAIM: Validate of F6 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(15);
        Log.SetModes('', '');
        R.Validate(F6, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## BX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1B []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1BX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2B []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2BX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1A []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1AX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2A []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2AX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## A []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## AX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F6=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F6_2()
    // CLAIM: Validate of F6 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(15);
        Log.SetModes('', '');
        R.Validate(F6, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## BX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1B []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1BX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2B []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2BX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1A []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1AX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2A []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2AX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## A []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## AX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F6=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F7_1()
    // CLAIM: Validate of F7 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(16);
        Log.SetModes('', '');
        R.Validate(F7, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F7_2()
    // CLAIM: Validate of F7 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(16);
        Log.SetModes('', '');
        R.Validate(F7, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Expect('log2', 'AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F8_1()
    // CLAIM: Validate of F8 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(17);
        Log.SetModes('', '');
        R.Validate(F8, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## BX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E1B []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E1BX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E2A []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E2AX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## A []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## AX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F8=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F8_2()
    // CLAIM: Validate of F8 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(17);
        Log.SetModes('', '');
        R.Validate(F8, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## BX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E1B []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E1BX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E2A []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E2AX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## A []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## AX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F8=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F9_1()
    // CLAIM: Validate of F9 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(18);
        Log.SetModes('', '');
        R.Validate(F9, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## BX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1B []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1BX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2B []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2BX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## T []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## TX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1A []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1AX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2A []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2AX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## A []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## AX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F9=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F9_2()
    // CLAIM: Validate of F9 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(18);
        Log.SetModes('', '');
        R.Validate(F9, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## BX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1B []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1BX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2B []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2BX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## T []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## TX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1A []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1AX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2A []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2AX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## A []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## AX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F10_1()
    // CLAIM: Validate of F10 with the extension validate triggers of that field; temporary variable of the stored table; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(19);
        Log.SetModes('', '');
        R.Validate(F10, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## BX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E2B []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E2BX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E1A []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E1AX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## A []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## AX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F10=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_Temp_F10_2()
    // CLAIM: Validate of F10 with the extension validate triggers of that field; temporary variable of the stored table; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(19);
        Log.SetModes('', '');
        R.Validate(F10, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## BX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E2B []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E2BX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E1A []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E1AX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## A []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## AX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F10=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F1_1()
    // CLAIM: Validate of F1 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(10);
        Log.SetModes('', '');
        R.Validate(F1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## BX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1B []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1BX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1A []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## E1AX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## A []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n ## AX []Code|YNN|3|A/A/x F1= | [Val: A]Code|YNN|2|A/A/x F1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F1_2()
    // CLAIM: Validate of F1 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(10);
        Log.SetModes('', '');
        R.Validate(F1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## BX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1B []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1BX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1A []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## E1AX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## A []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n ## AX []Code|YNN|3|A/A/x F1= | [Marked: Yes]Val|NYY|1|A/A/x F1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F2_1()
    // CLAIM: Validate of F2 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(11);
        Log.SetModes('', '');
        R.Validate(F2, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## BX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E1B []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E1BX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E2B []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## E2BX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## A []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n ## AX []Code|YNN|3|A/A/x F2= | [Val: A]Code|YNN|2|A/A/x F2=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F2=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F2_2()
    // CLAIM: Validate of F2 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(11);
        Log.SetModes('', '');
        R.Validate(F2, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## BX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E1B []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E1BX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E2B []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## E2BX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## A []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n ## AX []Code|YNN|3|A/A/x F2= | [Marked: Yes]Val|NYY|1|A/A/x F2=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F2=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F3_1()
    // CLAIM: Validate of F3 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(12);
        Log.SetModes('', '');
        R.Validate(F3, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E1B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E1BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E2B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E2BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E3B []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## E3BX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## A []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n ## AX []Code|YNN|3|A/A/x F3= | [Val: A]Code|YNN|2|A/A/x F3=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F3=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F3_2()
    // CLAIM: Validate of F3 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(12);
        Log.SetModes('', '');
        R.Validate(F3, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E1B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E1BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E2B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E2BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E3B []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## E3BX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## A []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n ## AX []Code|YNN|3|A/A/x F3= | [Marked: Yes]Val|NYY|1|A/A/x F3=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F3=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F4_1()
    // CLAIM: Validate of F4 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(13);
        Log.SetModes('', '');
        R.Validate(F4, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## BX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E1A []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E1AX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E2A []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## E2AX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## A []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n ## AX []Code|YNN|3|A/A/x F4= | [Val: A]Code|YNN|2|A/A/x F4=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F4=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F4_2()
    // CLAIM: Validate of F4 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(13);
        Log.SetModes('', '');
        R.Validate(F4, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## BX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E1A []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E1AX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E2A []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## E2AX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## A []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n ## AX []Code|YNN|3|A/A/x F4= | [Marked: Yes]Val|NYY|1|A/A/x F4=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F4=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F5_1()
    // CLAIM: Validate of F5 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(14);
        Log.SetModes('', '');
        R.Validate(F5, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## BX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E1A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E1AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E2A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E2AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E3A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## E3AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## A []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n ## AX []Code|YNN|3|A/A/x F5= | [Val: A]Code|YNN|2|A/A/x F5=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F5=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F5_2()
    // CLAIM: Validate of F5 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(14);
        Log.SetModes('', '');
        R.Validate(F5, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## BX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E1A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E1AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E2A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E2AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E3A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## E3AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## A []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n ## AX []Code|YNN|3|A/A/x F5= | [Marked: Yes]Val|NYY|1|A/A/x F5=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F5=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F6_1()
    // CLAIM: Validate of F6 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(15);
        Log.SetModes('', '');
        R.Validate(F6, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## BX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1B []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1BX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2B []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2BX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1A []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E1AX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2A []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## E2AX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## A []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n ## AX []Code|YNN|3|A/A/x F6= | [Val: A]Code|YNN|2|A/A/x F6=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F6=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F6_2()
    // CLAIM: Validate of F6 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(15);
        Log.SetModes('', '');
        R.Validate(F6, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## BX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1B []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1BX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2B []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2BX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1A []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E1AX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2A []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## E2AX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## A []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n ## AX []Code|YNN|3|A/A/x F6= | [Marked: Yes]Val|NYY|1|A/A/x F6=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F6=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F7_1()
    // CLAIM: Validate of F7 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(16);
        Log.SetModes('', '');
        R.Validate(F7, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3B []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3BX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E1AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E2AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## E3AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## A []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n ## AX []Code|YNN|3|A/A/x F7= | [Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F7=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F7_2()
    // CLAIM: Validate of F7 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(16);
        Log.SetModes('', '');
        R.Validate(F7, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3B []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3BX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E1AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E2AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## E3AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n ## A []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Expect('log2', 'AX []Code|YNN|3|A/A/x F7= | [Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F7=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F8_1()
    // CLAIM: Validate of F8 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(17);
        Log.SetModes('', '');
        R.Validate(F8, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## BX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E1B []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E1BX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E2A []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## E2AX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## A []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n ## AX []Code|YNN|3|A/A/x F8= | [Val: A]Code|YNN|2|A/A/x F8=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F8=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F8_2()
    // CLAIM: Validate of F8 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(17);
        Log.SetModes('', '');
        R.Validate(F8, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## BX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E1B []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E1BX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E2A []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## E2AX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## A []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n ## AX []Code|YNN|3|A/A/x F8= | [Marked: Yes]Val|NYY|1|A/A/x F8=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F8=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F9_1()
    // CLAIM: Validate of F9 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(18);
        Log.SetModes('', '');
        R.Validate(F9, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## BX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1B []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1BX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2B []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2BX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## T []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## TX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1A []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E1AX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2A []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## E2AX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## A []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n ## AX []Code|YNN|3|A/A/x F9= | [Val: A]Code|YNN|2|A/A/x F9=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F9=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F9_2()
    // CLAIM: Validate of F9 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(18);
        Log.SetModes('', '');
        R.Validate(F9, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## BX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1B []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1BX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2B []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2BX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## T []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## TX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1A []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E1AX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2A []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## E2AX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## A []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n ## AX []Code|YNN|3|A/A/x F9= | [Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F9=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F10_1()
    // CLAIM: Validate of F10 with the extension validate triggers of that field; table with TableType Temporary; start view SetRange(Val): every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(19);
        Log.SetModes('', '');
        R.Validate(F10, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## BX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E2B []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E2BX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E1A []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## E1AX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## A []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n ## AX []Code|YNN|3|A/A/x F10= | [Val: A]Code|YNN|2|A/A/x F10=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x F10=n');
        Observer.Verify();
    end;

    [Test]
    procedure Ext_TblTemp_F10_2()
    // CLAIM: Validate of F10 with the extension validate triggers of that field; table with TableType Temporary; start view key Val descending, marked only: every reader gets the one xRec, same view and values
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(19);
        Log.SetModes('', '');
        R.Validate(F10, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## BX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E2B []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E2BX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E1A []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## E1AX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## A []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n ## AX []Code|YNN|3|A/A/x F10= | [Marked: Yes]Val|NYY|1|A/A/x F10=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x F10=n');
        Observer.Verify();
    end;

    [Test]
    procedure Chgnone_Stored_C1_1()
    // CLAIM: Validate of C1, no reader changes the view of xRec; stored table; start view SetRange(Val): control for the Chg cells
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Chgnone_Stored_C1_2()
    // CLAIM: Validate of C1, no reader changes the view of xRec; stored table; start view key Val descending, marked only: control for the Chg cells
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBrange_Stored_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetRange; stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('range', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E2B [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E2BX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E3B [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E3BX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## T [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## TX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E1A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E1AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n');
        Observer.Expect('after', '[Val: B]Code|YNN|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBrange_Stored_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('range', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E2B [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E2BX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E3B [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E3BX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## T [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## TX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n');
        Observer.Expect('log2', 'E1A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E1AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E1A out [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E2A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E2AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E3A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E3AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n');
        Observer.Verify();
    end;






    [Test]
    procedure ChgBreset_Stored_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Reset; stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('reset', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('log2', 'E3AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBreset_Stored_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Reset; stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('reset', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBkey_Stored_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('key', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E2B [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E2BX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E3B [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E3BX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## T [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## TX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E1A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E1AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E1A out [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E2A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E3A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E3AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBkey_Stored_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('key', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBmark_Stored_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('mark', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E2B [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E2BX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E3B [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E3BX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## T [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## TX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E1AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E1A out [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E2A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E2AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E3A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E3AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n');
        Observer.Verify();
    end;






    [Test]
    procedure ChgBmark_Stored_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('mark', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgArange_Stored_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetRange; stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'range');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: B]Code|YNN|1|A/A/x C1=n');
        Observer.Expect('after', '[Val: B]Code|YNN|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgArange_Stored_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetRange; stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'range');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E2A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E2AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E3A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## E3AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## A [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n ## AX [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1= | [Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes, Val: B]Val|NYY|0|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAreset_Stored_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Reset; stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'reset');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAreset_Stored_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Reset; stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'reset');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | []Code|YNN|3|A/A/x C1=n');
        Observer.Expect('after', '[]Code|YNN|3|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAkey_Stored_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'key');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E2AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E3A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## E3AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## A [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n ## AX [Val: A]Val|NNN|2|A/A/x C1= | [Val: A]Val|NNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Val|NNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAkey_Stored_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'key');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAmark_Stored_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Mark with MarkedOnly; stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'mark');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: A]Code|YNN|2|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E2AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E3A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## E3AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## A [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n ## AX [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1= | [Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes, Val: A]Code|YYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAmark_Stored_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Mark with MarkedOnly; stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row";
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'mark');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Val|NYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Chgnone_Temp_C1_1()
    // CLAIM: Validate of C1, no reader changes the view of xRec; temporary variable of the stored table; start view SetRange(Val): control for the Chg cells
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Chgnone_Temp_C1_2()
    // CLAIM: Validate of C1, no reader changes the view of xRec; temporary variable of the stored table; start view key Val descending, marked only: control for the Chg cells
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBrange_Temp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('range', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBrange_Temp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('range', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBreset_Temp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('reset', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBreset_Temp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('reset', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBkey_Temp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('key', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBkey_Temp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('key', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBmark_Temp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('mark', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBmark_Temp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('mark', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgArange_Temp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetRange; temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'range');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgArange_Temp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetRange; temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'range');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAreset_Temp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Reset; temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'reset');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAreset_Temp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Reset; temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'reset');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAkey_Temp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'key');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAkey_Temp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'key');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAmark_Temp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V1Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'mark');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAmark_Temp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Mark with MarkedOnly; temporary variable of the stored table; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE Row" temporary;
    begin
        SeedRow(R);
        R.Get('A');
        V2Row(R);
        Log.SetFld(20);
        Log.SetModes('', 'mark');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Chgnone_TblTemp_C1_1()
    // CLAIM: Validate of C1, no reader changes the view of xRec; table with TableType Temporary; start view SetRange(Val): control for the Chg cells
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure Chgnone_TblTemp_C1_2()
    // CLAIM: Validate of C1, no reader changes the view of xRec; table with TableType Temporary; start view key Val descending, marked only: control for the Chg cells
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBrange_TblTemp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('range', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBrange_TblTemp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('range', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBreset_TblTemp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('reset', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBreset_TblTemp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('reset', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBkey_TblTemp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('key', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBkey_TblTemp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('key', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBmark_TblTemp_C1_1()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('mark', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgBmark_TblTemp_C1_2()
    // CLAIM: the extension E1 OnBeforeValidate trigger changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('mark', '');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgArange_TblTemp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetRange; table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'range');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgArange_TblTemp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetRange; table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'range');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Val: B]Code|YNN|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAreset_TblTemp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Reset; table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'reset');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAreset_TblTemp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Reset; table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'reset');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAkey_TblTemp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'key');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E3A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAkey_TblTemp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with SetCurrentKey with Ascending(false); table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'key');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX []Val|NNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAmark_TblTemp_C1_1()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view SetRange(Val): which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V1TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'mark');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('log2', 'E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Expect('after', '[Val: A]Code|YNN|2|A/A/x C1=n');
        Observer.Verify();
    end;

    [Test]
    procedure ChgAmark_TblTemp_C1_2()
    // CLAIM: the extension E1 OnAfterValidate trigger changes the view of xRec with Mark with MarkedOnly; table with TableType Temporary; start view key Val descending, marked only: which later readers of the same Validate see it, and Rec
    var
        R: Record "XE TRow";
    begin
        SeedTRow(R);
        R.Get('A');
        V2TRow(R);
        Log.SetFld(20);
        Log.SetModes('', 'mark');
        R.Validate(C1, 'n');
        ObserveLog(Log.Take());
        Observer.Observe('after', R.Snap());
        Observer.Expect('log1', 'B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1B out []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3B []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3BX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## T []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## TX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1AX []Code|YNN|3|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E1A out [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('log2', 'E2A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E2AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## E3AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## A [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n ## AX [Marked: Yes]Code|YYY|1|A/A/x C1= | [Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Expect('after', '[Marked: Yes]Val|NYY|1|A/A/x C1=n');
        Observer.Verify();
    end;
}
