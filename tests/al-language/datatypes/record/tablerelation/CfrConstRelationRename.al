// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Facts (al-runner 12901): which referencing fields follow the rename of a related row when their TableRelation has
//   where(F = const(X)). Class row "Mnn" holds member nn of CFR Kind in Opt, Enm, Cd and Tx; row M00 is blank. The rename
//   reads X as one value, as Validate does ("CFA Const Relation Tests"), and reads the row before the rename.
// Measured: Record.Rename and RecordRef.Rename; const over Option, Enum, Code and Text; filter("member") over Option.

enum 88831 "CFR Kind"
{
    value(0; Blank) { }
    value(1; "(A)") { }
    value(2; "A|B") { }
    value(3; "<>A") { }
    value(4; "A*") { }
    value(5; "A ") { }
    value(6; " A") { }
    value(7; A) { }
    value(8; B) { }
}

table 88831 "CFR Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Opt; Option) { OptionMembers = Blank,"(A)","A|B","<>A","A*","A "," A",A,B; }
        field(3; Enm; Enum "CFR Kind") { }
        field(4; Cd; Code[10]) { }
        field(5; Tx; Text[10]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

table 88832 "CFR User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; CdOwn; Code[10]) { }
        field(11; O1; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const("(A)")); }
        field(12; O2; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const("A|B")); }
        field(13; O3; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const("<>A")); }
        field(14; O4; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const("A*")); }
        field(15; O5; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const("A ")); }
        field(16; O6; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const(" A")); }
        field(17; O7; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const(A)); }
        field(18; OF1; Code[10]) { TableRelation = "CFR Class".Code where(Opt = filter("A|B")); }
        field(19; O8; Code[10]) { TableRelation = "CFR Class".Code where(Opt = const("A|B"), Cd = field(CdOwn)); }
        field(21; E1; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const("(A)")); }
        field(22; E2; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const("A|B")); }
        field(23; E3; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const("<>A")); }
        field(24; E4; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const("A*")); }
        field(25; E5; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const("A ")); }
        field(26; E6; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const(" A")); }
        field(27; E7; Code[10]) { TableRelation = "CFR Class".Code where(Enm = const(A)); }
        field(31; C1; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const('(A)')); }
        field(32; C2; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const('A|B')); }
        field(33; C3; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const('<>A')); }
        field(34; C4; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const('A*')); }
        field(35; C5; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const('A ')); }
        field(36; C6; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const(' A')); }
        field(37; C7; Code[10]) { TableRelation = "CFR Class".Code where(Cd = const('A')); }
        field(41; T1; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const('(A)')); }
        field(42; T2; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const('A|B')); }
        field(43; T3; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const('<>A')); }
        field(44; T4; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const('A*')); }
        field(45; T5; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const('A ')); }
        field(46; T6; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const(' A')); }
        field(47; T7; Code[10]) { TableRelation = "CFR Class".Code where(Tx = const('A')); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88833 "CFR Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Kind; Text[10]) { }
    }

    keys { key(PK; "Code", Kind) { Clustered = true; } }
}

table 88835 "CFR Pair User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; P; Code[10]) { TableRelation = "CFR Pair".Code where(Kind = const('A|B')); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 91340 "CFR Const Rename Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Code2(k: Integer): Code[10]
    begin
        exit('M0' + Format(k));
    end;

    local procedure Member(k: Integer): Text[10]
    begin
        case k of
            0: exit('');
            1: exit('(A)');
            2: exit('A|B');
            3: exit('<>A');
            4: exit('A*');
            5: exit('A ');
            6: exit(' A');
            7: exit('A');
            8: exit('B');
        end;
    end;

    local procedure Seed()
    var
        Class: Record "CFR Class";
        k: Integer;
    begin
        Class.DeleteAll();
        for k := 0 to 8 do begin
            Class.Init();
            Class."Code" := Code2(k);
            Class.Opt := k;
            Class.Enm := Enum::"CFR Kind".FromInteger(k);
            Class.Cd := Member(k);
            Class.Tx := Member(k);
            Class.Insert();
        end;
    end;

    // Every relation field of one CFR User row holds the old code; the fields that hold the new code afterwards followed.
    local procedure Follows(k: Integer; ViaRef: Boolean): Text
    var
        Class: Record "CFR Class";
        User: Record "CFR User";
        Ref: RecordRef;
        UserRef: RecordRef;
        Renamed: Code[10];
        i: Integer;
        Result: Text;
    begin
        Seed();
        Class.Get(Code2(k));
        User.DeleteAll();
        User.Init();
        User.PK := 1;
        User.CdOwn := Class.Cd;
        UserRef.GetTable(User);
        for i := 1 to UserRef.FieldCount do
            if UserRef.FieldIndex(i).Number >= 11 then
                if UserRef.FieldIndex(i).Number < 2000000000 then
                    UserRef.FieldIndex(i).Value := Class."Code";
        UserRef.Insert();
        Renamed := 'Z0' + Format(k);
        if ViaRef then begin
            Ref.GetTable(Class);
            Ref.Rename(Renamed);
        end else
            Class.Rename(Renamed);
        UserRef.Find();
        for i := 1 to UserRef.FieldCount do
            if UserRef.FieldIndex(i).Number >= 11 then
                if UserRef.FieldIndex(i).Number < 2000000000 then
                    if Format(UserRef.FieldIndex(i).Value) = Renamed then
                        Result += UserRef.FieldIndex(i).Name + ',';
        exit(Result);
    end;

    [Test]
    procedure Rename_ConstIsOneValueOfTheRenamedRow()
    begin
        Assert.AreEqual('', Follows(0, false), 'blank row');
        Assert.AreEqual('O1,E1,C1,T1,', Follows(1, false), 'row (A)');
        Assert.AreEqual('O2,OF1,O8,E2,C2,T2,', Follows(2, false), 'row A|B');
        Assert.AreEqual('O3,E3,C3,T3,', Follows(3, false), 'row <>A');
        Assert.AreEqual('O4,E4,C4,T4,', Follows(4, false), 'row A*');
        Assert.AreEqual('O5,E5,C5,C6,C7,T5,T7,', Follows(5, false), 'row with a trailing blank');
        Assert.AreEqual('O6,E6,C5,C6,C7,T6,', Follows(6, false), 'row with a leading blank');
        Assert.AreEqual('O7,E7,C5,C6,C7,T5,T7,', Follows(7, false), 'row A');
        Assert.AreEqual('', Follows(8, false), 'row B');
    end;

    [Test]
    procedure Rename_RecordRefReadsTheConstTheSame()
    begin
        Assert.AreEqual('O2,OF1,O8,E2,C2,T2,', Follows(2, true), 'row A|B through a RecordRef');
    end;

    // The condition is on the second key field, which the rename changes: [old>new=the referencing value].
    local procedure Pair(OldKind: Text[10]; NewKind: Text[10]): Text
    var
        P: Record "CFR Pair";
        U: Record "CFR Pair User";
    begin
        P.DeleteAll();
        U.DeleteAll();
        P."Code" := 'M';
        P.Kind := OldKind;
        P.Insert();
        U.PK := 1;
        U.P := 'M';
        U.Insert();
        P.Rename('Z', NewKind);
        U.Get(1);
        exit('[' + OldKind + '>' + NewKind + '=' + U.P + ']');
    end;

    [Test]
    procedure Rename_ConstOnAKeyFieldReadsTheRowBeforeTheRename()
    begin
        Assert.AreEqual('[A|B>A|B=Z]', Pair('A|B', 'A|B'), 'literal kept');
        Assert.AreEqual('[A>A=M]', Pair('A', 'A'), 'no literal match');
        Assert.AreEqual('[X>A|B=M]', Pair('X', 'A|B'), 'only the new row matches');
        Assert.AreEqual('[A|B>X=Z]', Pair('A|B', 'X'), 'only the old row matches');
        Assert.AreEqual('[X>A=M]', Pair('X', 'A'), 'new row matches the filter reading only');
    end;
}
