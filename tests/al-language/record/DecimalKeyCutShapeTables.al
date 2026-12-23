// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 55352-55368, 55371-55385, 55388-55389
// local object: every key shape (Decimal primary key, unique key, composite keys, a second key on the same field, a plain key), a delete
//   trigger and a delete subscriber need their own table; ids and names were free on master (check-object-ids.py).
// Probe: written against local BC 28.5 (standalone app), one run; every literal asserted is what that tier produced. AL Runner pull
//   request 10988. Extends DecimalKeyCutPk.al and DecimalKeyCutUq.al: read methods, write statements, the variable after a write of a
//   long value, composite, second and plain keys, triggers and subscribers. Cells those two files pin are not repeated here.
// Values: Hit = 0.00000000001234567891 (20 decimals), Long = 0.0000000000123456789199999999 (28 decimals, cut to 20 it is Hit), Lo and Hi
//   one unit of the 20th decimal below and above Hit. Rows: Id 1 = Lo (Amt 1), Id 2 = Hit (Amt 10), Id 3 = Hi (Amt 100). A row list is
//   the Ids in read order ('13' = rows 1 and 3), a sum is the sum of Amt.
// Facts:
// - Every key shape stores a Decimal key field cut to 20 decimals toward zero.
// - A filter value is compared cut, in every filter form, read method, write statement, CalcSums, FlowField and FlowFilter.
// - Exception: a filter for equality on the whole single-field Decimal primary key with more than 20 decimals. Statements that fetch rows
//   find nothing; Count, IsEmpty, CalcSums, ModifyAll and DeleteAll still see the row. ModifyAll and DeleteAll do nothing when a trigger
//   or a subscriber makes them go row by row.
// - The variable keeps the long value after Insert, Modify and Rename; Next, Find, Mark, RecordId and GetPosition work from the stored row.
// - Find('=') with the long value finds the row on the primary key and not on a secondary key on the Decimal field.
// Version differences: none measured (27 and 29 are proven by the CI of the pull request).
// BC versions: 27+

table 55352 "Dec Key PK"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 55353 "Dec Key Unique"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }
}

table 55354 "Dec Key PK Composite"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc, Id) { Clustered = true; }
    }
}

table 55355 "Dec Key Unique Composite"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc, Grp) { Unique = true; }
    }
}

table 55356 "Dec Key PK Second Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
        key(Second; Info, Dc) { }
    }
}

table 55357 "Dec Key Plain Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(PlainDc; Dc) { }
    }
}

table 55358 "Dec Key PK Triggers"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }

    trigger OnModify()
    var
        Val: Codeunit "Dec Key Values";
    begin
        Val.Log('M');
    end;

    trigger OnDelete()
    var
        Val: Codeunit "Dec Key Values";
    begin
        Val.Log('D');
    end;
}

table 55359 "Dec Key Unique Triggers"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }

    trigger OnModify()
    var
        Val: Codeunit "Dec Key Values";
    begin
        Val.Log('M');
    end;

    trigger OnDelete()
    var
        Val: Codeunit "Dec Key Values";
    begin
        Val.Log('D');
    end;
}

table 55360 "Dec Key PK Subscribers"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Dc) { Clustered = true; }
    }
}

table 55361 "Dec Key Unique Subs"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dc; Decimal) { }
        field(3; Grp; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Info; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueDc; Dc) { Unique = true; }
    }
}

table 55362 "Dec Key Trigger Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; What; Code[10]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 55363 "Dec Key Lookup Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; K; Decimal) { }
        field(3; KF; Decimal) { FieldClass = FlowFilter; }
        field(10; "Sum PK"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key PK".Amt where(Dc = field(K))); }
        field(11; "Cnt PK"; Integer) { FieldClass = FlowField; CalcFormula = count("Dec Key PK" where(Dc = field(K))); }
        field(12; "SumF PK"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key PK".Amt where(Dc = field(KF))); }
        field(13; "Sum Unique"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key Unique".Amt where(Dc = field(K))); }
        field(14; "Cnt Unique"; Integer) { FieldClass = FlowField; CalcFormula = count("Dec Key Unique" where(Dc = field(K))); }
        field(15; "SumF Unique"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key Unique".Amt where(Dc = field(KF))); }
        field(16; "Sum PK Composite"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key PK Composite".Amt where(Dc = field(K))); }
        field(17; "Cnt PK Composite"; Integer) { FieldClass = FlowField; CalcFormula = count("Dec Key PK Composite" where(Dc = field(K))); }
        field(18; "SumF PK Composite"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key PK Composite".Amt where(Dc = field(KF))); }
        field(19; "Sum Unique Composite"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key Unique Composite".Amt where(Dc = field(K))); }
        field(20; "Cnt Unique Composite"; Integer) { FieldClass = FlowField; CalcFormula = count("Dec Key Unique Composite" where(Dc = field(K))); }
        field(21; "SumF Unique Composite"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key Unique Composite".Amt where(Dc = field(KF))); }
        field(22; "Sum PK Second Key"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key PK Second Key".Amt where(Dc = field(K))); }
        field(23; "Cnt PK Second Key"; Integer) { FieldClass = FlowField; CalcFormula = count("Dec Key PK Second Key" where(Dc = field(K))); }
        field(24; "SumF PK Second Key"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key PK Second Key".Amt where(Dc = field(KF))); }
        field(25; "Sum Plain Key"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key Plain Key".Amt where(Dc = field(K))); }
        field(26; "Cnt Plain Key"; Integer) { FieldClass = FlowField; CalcFormula = count("Dec Key Plain Key" where(Dc = field(K))); }
        field(27; "SumF Plain Key"; Decimal) { FieldClass = FlowField; CalcFormula = sum("Dec Key Plain Key".Amt where(Dc = field(KF))); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 55364 "Dec Key Values"
{
    procedure Hit(): Decimal
    begin
        exit(0.00000000001234567891);
    end;

    procedure Val(Decimals: Integer): Decimal
    begin
        if Decimals = 28 then
            exit(0.0000000000123456789199999999);
        exit(Hit());
    end;

    procedure Lo(): Decimal
    begin
        exit(Hit() - 0.00000000000000000001);
    end;

    procedure Hi(): Decimal
    begin
        exit(Hit() + 0.00000000000000000001);
    end;

    procedure Log(What: Code[10])
    var
        L: Record "Dec Key Trigger Log";
    begin
        if L.FindLast() then;
        L.Id += 1;
        L.What := What;
        L.Insert();
    end;

    procedure Logged(What: Code[10]): Text
    var
        L: Record "Dec Key Trigger Log";
    begin
        L.SetRange(What, What);
        exit(Format(L.Count()));
    end;

    procedure ClearLog()
    var
        L: Record "Dec Key Trigger Log";
    begin
        L.DeleteAll();
    end;
}

codeunit 55365 "Dec Key Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"Dec Key PK Subscribers", OnAfterDeleteEvent, '', false, false)]
    local procedure PkSDeleted(var Rec: Record "Dec Key PK Subscribers"; RunTrigger: Boolean)
    var
        Val: Codeunit "Dec Key Values";
    begin
        if Rec.IsTemporary() then
            exit;
        Val.Log('D');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Dec Key PK Subscribers", OnAfterModifyEvent, '', false, false)]
    local procedure PkSModified(var Rec: Record "Dec Key PK Subscribers"; var xRec: Record "Dec Key PK Subscribers"; RunTrigger: Boolean)
    var
        Val: Codeunit "Dec Key Values";
    begin
        if Rec.IsTemporary() then
            exit;
        Val.Log('M');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Dec Key Unique Subs", OnAfterDeleteEvent, '', false, false)]
    local procedure UqSDeleted(var Rec: Record "Dec Key Unique Subs"; RunTrigger: Boolean)
    var
        Val: Codeunit "Dec Key Values";
    begin
        if Rec.IsTemporary() then
            exit;
        Val.Log('D');
    end;

    [EventSubscriber(ObjectType::Table, Database::"Dec Key Unique Subs", OnAfterModifyEvent, '', false, false)]
    local procedure UqSModified(var Rec: Record "Dec Key Unique Subs"; var xRec: Record "Dec Key Unique Subs"; RunTrigger: Boolean)
    var
        Val: Codeunit "Dec Key Values";
    begin
        if Rec.IsTemporary() then
            exit;
        Val.Log('M');
    end;
}

codeunit 55366 "Dec Key PK Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key PK";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key PK";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key PK"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'rename':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    V := Val.Val(28);
                    R.Rename(V);
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key PK"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key PK"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key PK"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key PK"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key PK"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key PK"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key PK";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key PK"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55367 "Dec Key Unique Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key Unique";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key Unique";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key Unique"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'modify':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    R.Dc := Val.Val(28);
                    R.Modify();
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key Unique"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key Unique"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key Unique"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key Unique"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key Unique"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key Unique"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key Unique";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key Unique"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55368 "Dec Key PK Composite Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key PK Composite";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key PK Composite";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key PK Composite"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'rename':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    V := Val.Val(28);
                    R.Rename(V, 2);
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key PK Composite"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key PK Composite"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key PK Composite"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key PK Composite"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key PK Composite"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key PK Composite"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key PK Composite";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key PK Composite"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55388 "Dec Key Unique Composite Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key Unique Composite";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key Unique Composite";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key Unique Composite"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'modify':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    R.Dc := Val.Val(28);
                    R.Modify();
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key Unique Composite"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key Unique Composite"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key Unique Composite"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key Unique Composite"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key Unique Composite"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key Unique Composite"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key Unique Composite";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key Unique Composite"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55389 "Dec Key PK Second Key Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key PK Second Key";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key PK Second Key";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key PK Second Key"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'rename':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    V := Val.Val(28);
                    R.Rename(V);
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key PK Second Key"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key PK Second Key"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key PK Second Key"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key PK Second Key"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key PK Second Key"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key PK Second Key"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key PK Second Key";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key PK Second Key"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55371 "Dec Key Plain Key Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key Plain Key";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key Plain Key";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key Plain Key"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'modify':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    R.Dc := Val.Val(28);
                    R.Modify();
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key Plain Key"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key Plain Key"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key Plain Key"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key Plain Key"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key Plain Key"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key Plain Key"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key Plain Key";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key Plain Key"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55372 "Dec Key PK Triggers Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key PK Triggers";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key PK Triggers";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key PK Triggers"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'rename':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    V := Val.Val(28);
                    R.Rename(V);
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key PK Triggers"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key PK Triggers"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key PK Triggers"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key PK Triggers"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key PK Triggers"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key PK Triggers"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key PK Triggers";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key PK Triggers"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55373 "Dec Key Unique Triggers Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key Unique Triggers";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key Unique Triggers";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key Unique Triggers"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'modify':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    R.Dc := Val.Val(28);
                    R.Modify();
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key Unique Triggers"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key Unique Triggers"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key Unique Triggers"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key Unique Triggers"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key Unique Triggers"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key Unique Triggers"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key Unique Triggers";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key Unique Triggers"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55374 "Dec Key PK Subscribers Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key PK Subscribers";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key PK Subscribers";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key PK Subscribers"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'rename':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    V := Val.Val(28);
                    R.Rename(V);
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key PK Subscribers"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key PK Subscribers"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key PK Subscribers"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key PK Subscribers"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key PK Subscribers"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key PK Subscribers"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key PK Subscribers";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key PK Subscribers"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}

codeunit 55375 "Dec Key Unique Subs Ops"
{
    var
        Val: Codeunit "Dec Key Values";

    procedure AddRow(Id: Integer; Dc: Decimal)
    var
        R: Record "Dec Key Unique Subs";
    begin
        R.Init();
        R.Id := Id;
        R.Dc := Dc;
        case Id of
            1:
                R.Amt := 1;
            2:
                R.Amt := 10;
            3:
                R.Amt := 100;
        end;
        R.Insert();
    end;

    procedure Clean()
    var
        R: Record "Dec Key Unique Subs";
    begin
        R.DeleteAll();
        Val.ClearLog();
    end;

    procedure Seed()
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(2, Val.Hit());
        AddRow(3, Val.Hi());
    end;

    // The variable R after a write of the long value: rows 1 (Lo) and 3 (Hi) exist, row 2 is written with the 28-decimal value.
    procedure PosState(var R: Record "Dec Key Unique Subs"; Write: Text; UseDcKey: Boolean)
    var
        V: Decimal;
    begin
        Clean();
        AddRow(1, Val.Lo());
        AddRow(3, Val.Hi());
        Clear(R);
        case Write of
            'insert':
                begin
                    R.Init();
                    R.Id := 2;
                    R.Dc := Val.Val(28);
                    R.Amt := 10;
                    R.Insert();
                end;
            'modify':
                begin
                    AddRow(2, 5);
                    R.SetRange(Id, 2);
                    R.FindFirst();
                    R.Reset();
                    R.Dc := Val.Val(28);
                    R.Modify();
                end;
        end;
        if UseDcKey then
            R.SetCurrentKey(Dc);
    end;

    procedure KeyState(var R: Record "Dec Key Unique Subs"; Decimals: Integer; Id: Integer)
    begin
        Clear(R);
        R.SetCurrentKey(Dc);
        R.Id := Id;
        R.Dc := Val.Val(Decimals);
    end;

    procedure SetF(var R: Record "Dec Key Unique Subs"; Form: Text; Decimals: Integer)
    var
        V: Decimal;
    begin
        V := Val.Val(Decimals);
        R.Reset();
        case Form of
            'eq':
                R.SetRange(Dc, V);
            'eqf':
                R.SetFilter(Dc, '%1', V);
            'lt':
                R.SetFilter(Dc, '<%1', V);
            'gt':
                R.SetFilter(Dc, '>%1', V);
            'le':
                R.SetFilter(Dc, '<=%1', V);
            'ge':
                R.SetFilter(Dc, '>=%1', V);
            'ne':
                R.SetFilter(Dc, '<>%1', V);
            'rngto':
                R.SetRange(Dc, Val.Lo(), V);
            'rngfrom':
                R.SetRange(Dc, V, Val.Hi());
            'or':
                R.SetFilter(Dc, '%1|%2', V, Val.Hi());
            'fg2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Dc, V);
                    R.FilterGroup(0);
                end;
        end;
    end;

    procedure IdOf(Found: Boolean; var R: Record "Dec Key Unique Subs"): Text
    begin
        if not Found then
            exit('none');
        exit(Format(R.Id));
    end;

    procedure Walk(var R: Record "Dec Key Unique Subs"; Which: Text; Step: Integer): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.Find(Which) then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next(Step) = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure WalkSet(var R: Record "Dec Key Unique Subs"): Text
    var
        Out: Text;
        Seen: Integer;
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
            Seen += 1;
        until (R.Next() = 0) or (Seen >= 9);
        exit(Out);
    end;

    procedure StepOf(var R: Record "Dec Key Unique Subs"; Step: Integer): Text
    var
        Moved: Integer;
    begin
        Moved := R.Next(Step);
        if Moved = 0 then
            exit('0');
        exit(Format(Moved) + ':' + Format(R.Id));
    end;

    procedure Rows(Info: Text): Text
    var
        R: Record "Dec Key Unique Subs";
        Out: Text;
    begin
        // every row of the table, read by Id (the Decimal field is not part of this read)
        if Info <> '' then
            R.SetRange(Info, Info);
        R.SetCurrentKey(Id);
        if not R.FindSet() then
            exit('none');
        repeat
            Out += Format(R.Id);
        until R.Next() = 0;
        exit(Out);
    end;

    procedure Fresh(var R: Record "Dec Key Unique Subs"; Id: Integer): Boolean
    begin
        Clear(R);
        R.SetRange(Id, Id);
        if not R.FindFirst() then
            exit(false);
        R.Reset();
        exit(true);
    end;
}
