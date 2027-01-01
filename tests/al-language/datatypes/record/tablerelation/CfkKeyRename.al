// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Facts (al-runner 12990): which referencing fields follow a Rename that changes a primary key field a where() of their
//   TableRelation names. BC reads the condition against the row as it was before the rename, for a plain const(), for
//   const('A|B') and for filter(). Each cell seeds one related row (Typ, 'M') and one referencing row holding 'M' in
//   every relation field; the result names the fields that hold the new code afterwards.
//   K = plain const('A'), U = const('A|B'), F = filter of one value, R = filter of a range.
// Measured: Code and Option with every form; Text, Enum, Integer and Boolean with const() and filter() of one value.

enum 88910 "CFK Kind"
{
    value(0; Blank) { }
    value(1; A) { }
    value(2; D) { }
}

table 88924 "CFK Code Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Typ; Code[10]) { }
        field(2; "Code"; Code[10]) { }
    }

    keys { key(PK; Typ, "Code") { Clustered = true; } }
}

table 88925 "CFK Code User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Code Class".Code where(Typ = const('A')); }
        field(12; U; Code[10]) { TableRelation = "CFK Code Class".Code where(Typ = const('A|B')); }
        field(13; F; Code[10]) { TableRelation = "CFK Code Class".Code where(Typ = filter('A')); }
        field(14; R; Code[10]) { TableRelation = "CFK Code Class".Code where(Typ = filter('A' .. 'C')); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88926 "CFK Opt Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Opt; Option) { OptionMembers = " ",A,"A|B",B,D; }
        field(2; "Code"; Code[10]) { }
    }

    keys { key(PK; Opt, "Code") { Clustered = true; } }
}

table 88927 "CFK Opt User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Opt Class".Code where(Opt = const(A)); }
        field(12; U; Code[10]) { TableRelation = "CFK Opt Class".Code where(Opt = const("A|B")); }
        field(13; F; Code[10]) { TableRelation = "CFK Opt Class".Code where(Opt = filter(A)); }
        field(14; R; Code[10]) { TableRelation = "CFK Opt Class".Code where(Opt = filter(A .. B)); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88928 "CFK Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Typ; Code[10]) { }
    }

    keys { key(PK; "Code", Typ) { Clustered = true; } }
}

table 88929 "CFK Pair User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Pair".Code where(Typ = const('A')); }
        field(14; R; Code[10]) { TableRelation = "CFK Pair".Code where(Typ = filter('A' .. 'C')); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88930 "CFK Text Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Typ; Text[10]) { }
        field(2; "Code"; Code[10]) { }
    }

    keys { key(PK; Typ, "Code") { Clustered = true; } }
}

table 88931 "CFK Text User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Text Class".Code where(Typ = const('A')); }
        field(13; F; Code[10]) { TableRelation = "CFK Text Class".Code where(Typ = filter('A')); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88932 "CFK Enum Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Typ; Enum "CFK Kind") { }
        field(2; "Code"; Code[10]) { }
    }

    keys { key(PK; Typ, "Code") { Clustered = true; } }
}

table 88933 "CFK Enum User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Enum Class".Code where(Typ = const(A)); }
        field(13; F; Code[10]) { TableRelation = "CFK Enum Class".Code where(Typ = filter(A)); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88920 "CFK Int Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Typ; Integer) { }
        field(2; "Code"; Code[10]) { }
    }

    keys { key(PK; Typ, "Code") { Clustered = true; } }
}

table 88921 "CFK Int User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Int Class".Code where(Typ = const(1)); }
        field(13; F; Code[10]) { TableRelation = "CFK Int Class".Code where(Typ = filter(1)); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

table 88922 "CFK Bool Class"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Typ; Boolean) { }
        field(2; "Code"; Code[10]) { }
    }

    keys { key(PK; Typ, "Code") { Clustered = true; } }
}

table 88923 "CFK Bool User"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(11; K; Code[10]) { TableRelation = "CFK Bool Class".Code where(Typ = const(true)); }
        field(13; F; Code[10]) { TableRelation = "CFK Bool Class".Code where(Typ = filter(true)); }
    }

    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 91341 "CFK Key Rename Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure CodeCell(OldTyp: Code[10]; NewTyp: Code[10]): Text
    var
        Class: Record "CFK Code Class";
        User: Record "CFK Code User";
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class.Typ := OldTyp;
        Class."Code" := 'M';
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.U := 'M';
        User.F := 'M';
        User.R := 'M';
        User.Insert();
        Class.Rename(NewTyp, 'Z');
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.U = 'Z' then Result += 'U';
        if User.F = 'Z' then Result += 'F';
        if User.R = 'Z' then Result += 'R';
        exit(Result);
    end;

    local procedure OptCell(OldOpt: Integer; NewOpt: Integer): Text
    var
        Class: Record "CFK Opt Class";
        User: Record "CFK Opt User";
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class.Opt := OldOpt;
        Class."Code" := 'M';
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.U := 'M';
        User.F := 'M';
        User.R := 'M';
        User.Insert();
        Class.Rename(NewOpt, 'Z');
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.U = 'Z' then Result += 'U';
        if User.F = 'Z' then Result += 'F';
        if User.R = 'Z' then Result += 'R';
        exit(Result);
    end;

    local procedure PairCell(OldTyp: Code[10]; NewTyp: Code[10]): Text
    var
        Class: Record "CFK Pair";
        User: Record "CFK Pair User";
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class."Code" := 'M';
        Class.Typ := OldTyp;
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.R := 'M';
        User.Insert();
        Class.Rename('Z', NewTyp);
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.R = 'Z' then Result += 'R';
        exit(Result);
    end;

    local procedure TextCell(OldTyp: Text[10]; NewTyp: Text[10]; ViaRef: Boolean): Text
    var
        Class: Record "CFK Text Class";
        User: Record "CFK Text User";
        Ref: RecordRef;
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class.Typ := OldTyp;
        Class."Code" := 'M';
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.F := 'M';
        User.Insert();
        if ViaRef then begin
            Ref.GetTable(Class);
            Ref.Rename(NewTyp, 'Z');
        end else
            Class.Rename(NewTyp, 'Z');
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.F = 'Z' then Result += 'F';
        exit(Result);
    end;

    local procedure EnumCell(OldTyp: Enum "CFK Kind"; NewTyp: Enum "CFK Kind"): Text
    var
        Class: Record "CFK Enum Class";
        User: Record "CFK Enum User";
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class.Typ := OldTyp;
        Class."Code" := 'M';
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.F := 'M';
        User.Insert();
        Class.Rename(NewTyp, 'Z');
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.F = 'Z' then Result += 'F';
        exit(Result);
    end;

    local procedure IntCell(OldTyp: Integer; NewTyp: Integer): Text
    var
        Class: Record "CFK Int Class";
        User: Record "CFK Int User";
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class.Typ := OldTyp;
        Class."Code" := 'M';
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.F := 'M';
        User.Insert();
        Class.Rename(NewTyp, 'Z');
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.F = 'Z' then Result += 'F';
        exit(Result);
    end;

    local procedure BoolCell(OldTyp: Boolean; NewTyp: Boolean): Text
    var
        Class: Record "CFK Bool Class";
        User: Record "CFK Bool User";
        Result: Text;
    begin
        Class.DeleteAll();
        User.DeleteAll();
        Class.Typ := OldTyp;
        Class."Code" := 'M';
        Class.Insert();
        User.PK := 1;
        User.K := 'M';
        User.F := 'M';
        User.Insert();
        Class.Rename(NewTyp, 'Z');
        User.Get(1);
        if User.K = 'Z' then Result += 'K';
        if User.F = 'Z' then Result += 'F';
        exit(Result);
    end;

    [Test]
    procedure Rename_BothKeyFieldsReadTheConditionOnTheRowBefore()
    begin
        Assert.AreEqual('KFR', CodeCell('A', 'D'), 'A to D');
        Assert.AreEqual('', CodeCell('D', 'A'), 'D to A');
        Assert.AreEqual('KFR', CodeCell('A', 'B'), 'A to B');
        Assert.AreEqual('R', CodeCell('B', 'A'), 'B to A');
        Assert.AreEqual('UR', CodeCell('A|B', 'D'), 'A|B to D');
        Assert.AreEqual('', CodeCell('D', 'A|B'), 'D to A|B');
        Assert.AreEqual('', CodeCell('D', 'E'), 'D to E');
    end;

    [Test]
    procedure Rename_CodeFieldOnly()
    begin
        Assert.AreEqual('KFR', CodeCell('A', 'A'), 'A stays');
        Assert.AreEqual('UR', CodeCell('A|B', 'A|B'), 'A|B stays');
        Assert.AreEqual('', CodeCell('D', 'D'), 'D stays');
    end;

    [Test]
    procedure Rename_OptionKeyFieldReadsTheRowBefore()
    begin
        Assert.AreEqual('KFR', OptCell(1, 4), 'A to D');
        Assert.AreEqual('', OptCell(4, 1), 'D to A');
        Assert.AreEqual('KFR', OptCell(1, 3), 'A to B');
        Assert.AreEqual('R', OptCell(3, 1), 'B to A');
        Assert.AreEqual('UR', OptCell(2, 4), 'A|B to D');
        Assert.AreEqual('', OptCell(4, 2), 'D to A|B');
        Assert.AreEqual('KFR', OptCell(1, 1), 'A stays');
        Assert.AreEqual('UR', OptCell(2, 2), 'A|B stays');
    end;

    [Test]
    procedure Rename_TheConditionFieldIsTheSecondKeyField()
    begin
        Assert.AreEqual('KR', PairCell('A', 'D'), 'A to D');
        Assert.AreEqual('', PairCell('D', 'A'), 'D to A');
        Assert.AreEqual('KR', PairCell('A', 'A'), 'A stays');
        Assert.AreEqual('', PairCell('D', 'D'), 'D stays');
    end;

    [Test]
    procedure Rename_OtherKeyTypesReadTheRowBefore()
    begin
        Assert.AreEqual('KF', TextCell('A', 'D', false), 'Text A to D');
        Assert.AreEqual('', TextCell('D', 'A', false), 'Text D to A');
        Assert.AreEqual('KF', TextCell('A', 'D', true), 'Text A to D by RecordRef');
        Assert.AreEqual('KF', EnumCell(Enum::"CFK Kind"::A, Enum::"CFK Kind"::D), 'Enum A to D');
        Assert.AreEqual('', EnumCell(Enum::"CFK Kind"::D, Enum::"CFK Kind"::A), 'Enum D to A');
        Assert.AreEqual('KF', IntCell(1, 4), 'Integer 1 to 4');
        Assert.AreEqual('', IntCell(4, 1), 'Integer 4 to 1');
        Assert.AreEqual('KF', BoolCell(true, false), 'Boolean true to false');
        Assert.AreEqual('', BoolCell(false, true), 'Boolean false to true');
    end;
}
