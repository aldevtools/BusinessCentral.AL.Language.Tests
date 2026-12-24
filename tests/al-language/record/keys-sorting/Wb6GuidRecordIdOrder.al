// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160).
// Probe (an outside suite, issue 6924): the order of a key on a Guid field and on a RecordId field, stored and temporary.
// BC versions: 27, 28, 29

table 70027 "WB6 Ord"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; L; Text[60]) { }
        field(3; G; Guid) { }
        field(4; R; RecordId) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByGuid; G) { }
        key(ByRecId; R) { }
    }
}

table 70028 "WB6 Ord Guid PK"
{
    fields
    {
        field(1; G; Guid) { }
        field(2; L; Text[60]) { }
    }
    keys
    {
        key(PK; G) { Clustered = true; }
    }
}

table 70029 "WB6 Tgt Code"
{
    fields
    {
        field(1; C; Code[20]) { }
    }
    keys
    {
        key(PK; C) { Clustered = true; }
    }
}

table 70037 "WB6 Tgt Int"
{
    fields
    {
        field(1; I; Integer) { }
    }
    keys
    {
        key(PK; I) { Clustered = true; }
    }
}

table 70042 "WB6 Tgt Big"
{
    fields
    {
        field(1; B; BigInteger) { }
    }
    keys
    {
        key(PK; B) { Clustered = true; }
    }
}

table 70049 "WB6 Tgt Text"
{
    fields
    {
        field(1; T; Text[20]) { }
    }
    keys
    {
        key(PK; T) { Clustered = true; }
    }
}

table 70102 "WB6 Tgt Comp"
{
    fields
    {
        field(1; C; Code[20]) { }
        field(2; I; Integer) { }
    }
    keys
    {
        key(PK; C, I) { Clustered = true; }
    }
}

table 70103 "WB6 Tgt Guid"
{
    fields
    {
        field(1; G; Guid) { }
    }
    keys
    {
        key(PK; G) { Clustered = true; }
    }
}

table 70143 "WB6 Tgt Low"
{
    fields
    {
        field(1; I; Integer) { }
    }
    keys
    {
        key(PK; I) { Clustered = true; }
    }
}

table 70144 "WB6 Tgt High"
{
    fields
    {
        field(1; I; Integer) { }
    }
    keys
    {
        key(PK; I) { Clustered = true; }
    }
}

table 70104 "WB6 Tgt Opt"
{
    fields
    {
        field(1; V; Option) { OptionMembers = A,B,C,D; }
    }
    keys
    {
        key(PK; V) { Clustered = true; }
    }
}

table 70105 "WB6 Tgt Bool"
{
    fields
    {
        field(1; V; Boolean) { }
    }
    keys
    {
        key(PK; V) { Clustered = true; }
    }
}

table 70106 "WB6 Tgt Date"
{
    fields
    {
        field(1; V; Date) { }
    }
    keys
    {
        key(PK; V) { Clustered = true; }
    }
}

table 70111 "WB6 Tgt Time"
{
    fields
    {
        field(1; V; Time) { }
    }
    keys
    {
        key(PK; V) { Clustered = true; }
    }
}

table 70112 "WB6 Tgt DT"
{
    fields
    {
        field(1; V; DateTime) { }
    }
    keys
    {
        key(PK; V) { Clustered = true; }
    }
}

table 70109 "WB6 Tgt Dec"
{
    fields
    {
        field(1; V; Decimal) { }
    }
    keys
    {
        key(PK; V) { Clustered = true; }
    }
}

query 70146 "WB6 Ord Query"
{
    OrderBy = ascending(G);
    elements
    {
        dataitem(Ord; "WB6 Ord")
        {
            column(L; L) { }
            column(G; G) { }
        }
    }
}

codeunit 70104 "WB6 Guid RecordId Order Tests"
{
    Subtype = Test;

    [Test]
    procedure Guid_Positions_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddG(P, 2, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddG(P, 3, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddG(P, 4, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddG(P, 5, 'b15', '{00000000-0000-0000-0000-000000000001}');
        AddG(P, 6, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddG(P, 7, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddG(P, 8, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddG(P, 9, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddG(P, 10, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddG(P, 11, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddG(P, 12, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddG(P, 13, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddG(P, 14, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddG(P, 15, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddG(P, 16, 'b12', '{00000000-0000-0000-0000-000001000000}');
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b00,b01,b02,b03,b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Positions_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddG(P, 2, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddG(P, 3, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddG(P, 4, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddG(P, 5, 'b15', '{00000000-0000-0000-0000-000000000001}');
        AddG(P, 6, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddG(P, 7, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddG(P, 8, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddG(P, 9, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddG(P, 10, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddG(P, 11, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddG(P, 12, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddG(P, 13, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddG(P, 14, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddG(P, 15, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddG(P, 16, 'b12', '{00000000-0000-0000-0000-000001000000}');
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b00,b01,b02,b03,b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Positions_PK()
    var
        P: Record "WB6 Ord Guid PK";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddPKG(P, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddPKG(P, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddPKG(P, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddPKG(P, 'b15', '{00000000-0000-0000-0000-000000000001}');
        AddPKG(P, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddPKG(P, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddPKG(P, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddPKG(P, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddPKG(P, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddPKG(P, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddPKG(P, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddPKG(P, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddPKG(P, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddPKG(P, 'b12', '{00000000-0000-0000-0000-000001000000}');
        Observer.Observe('order', OrderPK(P));
        Observer.Expect('order', 'b00,b01,b02,b03,b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Positions_PKTemp()
    var
        P: Record "WB6 Ord Guid PK" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddPKG(P, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddPKG(P, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddPKG(P, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddPKG(P, 'b15', '{00000000-0000-0000-0000-000000000001}');
        AddPKG(P, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddPKG(P, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddPKG(P, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddPKG(P, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddPKG(P, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddPKG(P, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddPKG(P, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddPKG(P, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddPKG(P, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddPKG(P, 'b12', '{00000000-0000-0000-0000-000001000000}');
        Observer.Observe('order', OrderPK(P));
        Observer.Expect('order', 'b00,b01,b02,b03,b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Unsigned_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b15=FF', '{00000000-0000-0000-0000-0000000000FF}');
        AddG(P, 2, 'b15=80', '{00000000-0000-0000-0000-000000000080}');
        AddG(P, 3, 'b15=7F', '{00000000-0000-0000-0000-00000000007F}');
        AddG(P, 4, 'b10=FF', '{00000000-0000-0000-0000-FF0000000000}');
        AddG(P, 5, 'b10=80', '{00000000-0000-0000-0000-800000000000}');
        AddG(P, 6, 'b10=7F', '{00000000-0000-0000-0000-7F0000000000}');
        AddG(P, 7, 'b08=FF', '{00000000-0000-0000-FF00-000000000000}');
        AddG(P, 8, 'b08=80', '{00000000-0000-0000-8000-000000000000}');
        AddG(P, 9, 'b08=7F', '{00000000-0000-0000-7F00-000000000000}');
        AddG(P, 10, 'b06=FF', '{00000000-0000-FF00-0000-000000000000}');
        AddG(P, 11, 'b06=80', '{00000000-0000-8000-0000-000000000000}');
        AddG(P, 12, 'b06=7F', '{00000000-0000-7F00-0000-000000000000}');
        AddG(P, 13, 'b04=FF', '{00000000-FF00-0000-0000-000000000000}');
        AddG(P, 14, 'b04=80', '{00000000-8000-0000-0000-000000000000}');
        AddG(P, 15, 'b04=7F', '{00000000-7F00-0000-0000-000000000000}');
        AddG(P, 16, 'b03=FF', '{000000FF-0000-0000-0000-000000000000}');
        AddG(P, 17, 'b03=80', '{00000080-0000-0000-0000-000000000000}');
        AddG(P, 18, 'b03=7F', '{0000007F-0000-0000-0000-000000000000}');
        AddG(P, 19, 'b00=FF', '{FF000000-0000-0000-0000-000000000000}');
        AddG(P, 20, 'b00=80', '{80000000-0000-0000-0000-000000000000}');
        AddG(P, 21, 'b00=7F', '{7F000000-0000-0000-0000-000000000000}');
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b00=7F,b00=80,b00=FF,b03=7F,b03=80,b03=FF,b04=7F,b04=80,b04=FF,b06=7F,b06=80,b06=FF,b08=7F,b08=80,b08=FF,b15=7F,b15=80,b15=FF,b10=7F,b10=80,b10=FF,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Unsigned_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b15=FF', '{00000000-0000-0000-0000-0000000000FF}');
        AddG(P, 2, 'b15=80', '{00000000-0000-0000-0000-000000000080}');
        AddG(P, 3, 'b15=7F', '{00000000-0000-0000-0000-00000000007F}');
        AddG(P, 4, 'b10=FF', '{00000000-0000-0000-0000-FF0000000000}');
        AddG(P, 5, 'b10=80', '{00000000-0000-0000-0000-800000000000}');
        AddG(P, 6, 'b10=7F', '{00000000-0000-0000-0000-7F0000000000}');
        AddG(P, 7, 'b08=FF', '{00000000-0000-0000-FF00-000000000000}');
        AddG(P, 8, 'b08=80', '{00000000-0000-0000-8000-000000000000}');
        AddG(P, 9, 'b08=7F', '{00000000-0000-0000-7F00-000000000000}');
        AddG(P, 10, 'b06=FF', '{00000000-0000-FF00-0000-000000000000}');
        AddG(P, 11, 'b06=80', '{00000000-0000-8000-0000-000000000000}');
        AddG(P, 12, 'b06=7F', '{00000000-0000-7F00-0000-000000000000}');
        AddG(P, 13, 'b04=FF', '{00000000-FF00-0000-0000-000000000000}');
        AddG(P, 14, 'b04=80', '{00000000-8000-0000-0000-000000000000}');
        AddG(P, 15, 'b04=7F', '{00000000-7F00-0000-0000-000000000000}');
        AddG(P, 16, 'b03=FF', '{000000FF-0000-0000-0000-000000000000}');
        AddG(P, 17, 'b03=80', '{00000080-0000-0000-0000-000000000000}');
        AddG(P, 18, 'b03=7F', '{0000007F-0000-0000-0000-000000000000}');
        AddG(P, 19, 'b00=FF', '{FF000000-0000-0000-0000-000000000000}');
        AddG(P, 20, 'b00=80', '{80000000-0000-0000-0000-000000000000}');
        AddG(P, 21, 'b00=7F', '{7F000000-0000-0000-0000-000000000000}');
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b00=7F,b00=80,b00=FF,b03=7F,b03=80,b03=FF,b04=7F,b04=80,b04=FF,b06=7F,b06=80,b06=FF,b08=7F,b08=80,b08=FF,b15=7F,b15=80,b15=FF,b10=7F,b10=80,b10=FF,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Unsigned_PK()
    var
        P: Record "WB6 Ord Guid PK";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddPKG(P, 'b15=FF', '{00000000-0000-0000-0000-0000000000FF}');
        AddPKG(P, 'b15=80', '{00000000-0000-0000-0000-000000000080}');
        AddPKG(P, 'b15=7F', '{00000000-0000-0000-0000-00000000007F}');
        AddPKG(P, 'b10=FF', '{00000000-0000-0000-0000-FF0000000000}');
        AddPKG(P, 'b10=80', '{00000000-0000-0000-0000-800000000000}');
        AddPKG(P, 'b10=7F', '{00000000-0000-0000-0000-7F0000000000}');
        AddPKG(P, 'b08=FF', '{00000000-0000-0000-FF00-000000000000}');
        AddPKG(P, 'b08=80', '{00000000-0000-0000-8000-000000000000}');
        AddPKG(P, 'b08=7F', '{00000000-0000-0000-7F00-000000000000}');
        AddPKG(P, 'b06=FF', '{00000000-0000-FF00-0000-000000000000}');
        AddPKG(P, 'b06=80', '{00000000-0000-8000-0000-000000000000}');
        AddPKG(P, 'b06=7F', '{00000000-0000-7F00-0000-000000000000}');
        AddPKG(P, 'b04=FF', '{00000000-FF00-0000-0000-000000000000}');
        AddPKG(P, 'b04=80', '{00000000-8000-0000-0000-000000000000}');
        AddPKG(P, 'b04=7F', '{00000000-7F00-0000-0000-000000000000}');
        AddPKG(P, 'b03=FF', '{000000FF-0000-0000-0000-000000000000}');
        AddPKG(P, 'b03=80', '{00000080-0000-0000-0000-000000000000}');
        AddPKG(P, 'b03=7F', '{0000007F-0000-0000-0000-000000000000}');
        AddPKG(P, 'b00=FF', '{FF000000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b00=80', '{80000000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b00=7F', '{7F000000-0000-0000-0000-000000000000}');
        Observer.Observe('order', OrderPK(P));
        Observer.Expect('order', 'b00=7F,b00=80,b00=FF,b03=7F,b03=80,b03=FF,b04=7F,b04=80,b04=FF,b06=7F,b06=80,b06=FF,b08=7F,b08=80,b08=FF,b15=7F,b15=80,b15=FF,b10=7F,b10=80,b10=FF,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Unsigned_PKTemp()
    var
        P: Record "WB6 Ord Guid PK" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddPKG(P, 'b15=FF', '{00000000-0000-0000-0000-0000000000FF}');
        AddPKG(P, 'b15=80', '{00000000-0000-0000-0000-000000000080}');
        AddPKG(P, 'b15=7F', '{00000000-0000-0000-0000-00000000007F}');
        AddPKG(P, 'b10=FF', '{00000000-0000-0000-0000-FF0000000000}');
        AddPKG(P, 'b10=80', '{00000000-0000-0000-0000-800000000000}');
        AddPKG(P, 'b10=7F', '{00000000-0000-0000-0000-7F0000000000}');
        AddPKG(P, 'b08=FF', '{00000000-0000-0000-FF00-000000000000}');
        AddPKG(P, 'b08=80', '{00000000-0000-0000-8000-000000000000}');
        AddPKG(P, 'b08=7F', '{00000000-0000-0000-7F00-000000000000}');
        AddPKG(P, 'b06=FF', '{00000000-0000-FF00-0000-000000000000}');
        AddPKG(P, 'b06=80', '{00000000-0000-8000-0000-000000000000}');
        AddPKG(P, 'b06=7F', '{00000000-0000-7F00-0000-000000000000}');
        AddPKG(P, 'b04=FF', '{00000000-FF00-0000-0000-000000000000}');
        AddPKG(P, 'b04=80', '{00000000-8000-0000-0000-000000000000}');
        AddPKG(P, 'b04=7F', '{00000000-7F00-0000-0000-000000000000}');
        AddPKG(P, 'b03=FF', '{000000FF-0000-0000-0000-000000000000}');
        AddPKG(P, 'b03=80', '{00000080-0000-0000-0000-000000000000}');
        AddPKG(P, 'b03=7F', '{0000007F-0000-0000-0000-000000000000}');
        AddPKG(P, 'b00=FF', '{FF000000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b00=80', '{80000000-0000-0000-0000-000000000000}');
        AddPKG(P, 'b00=7F', '{7F000000-0000-0000-0000-000000000000}');
        Observer.Observe('order', OrderPK(P));
        Observer.Expect('order', 'b00=7F,b00=80,b00=FF,b03=7F,b03=80,b03=FF,b04=7F,b04=80,b04=FF,b06=7F,b06=80,b06=FF,b08=7F,b08=80,b08=FF,b15=7F,b15=80,b15=FF,b10=7F,b10=80,b10=FF,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Code_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[9]', RidCode('9'));
        AddR(P, 2, '[AB]', RidCode('AB'));
        AddR(P, 3, '[Ä]', RidCode('Ä'));
        AddR(P, 4, '[]', RidCode(''));
        AddR(P, 5, '[1A]', RidCode('1A'));
        AddR(P, 6, '[_]', RidCode('_'));
        AddR(P, 7, '[A10]', RidCode('A10'));
        AddR(P, 8, '[10]', RidCode('10'));
        AddR(P, 9, '[B]', RidCode('B'));
        AddR(P, 10, '[É]', RidCode('É'));
        AddR(P, 11, '[1]', RidCode('1'));
        AddR(P, 12, '[A]', RidCode('A'));
        AddR(P, 13, '[-1]', RidCode('-1'));
        AddR(P, 14, '[A2]', RidCode('A2'));
        AddR(P, 15, '[11]', RidCode('11'));
        AddR(P, 16, '[Z]', RidCode('Z'));
        AddR(P, 17, '[.]', RidCode('.'));
        AddR(P, 18, '[2]', RidCode('2'));
        AddR(P, 19, '[AA]', RidCode('AA'));
        AddR(P, 20, '[A B]', RidCode('A B'));
        AddR(P, 21, '[A9]', RidCode('A9'));
        AddR(P, 22, '[100]', RidCode('100'));
        AddR(P, 23, '[ABCDEFGHIJ]', RidCode('ABCDEFGHIJ'));
        AddR(P, 24, '[A1]', RidCode('A1'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[],[1],[2],[9],[10],[11],[100],[-1],[.],[1A],[A],[A B],[A1],[A10],[A2],[A9],[AA],[AB],[ABCDEFGHIJ],[B],[Z],[_],[Ä],[É],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Code_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[9]', RidCode('9'));
        AddR(P, 2, '[AB]', RidCode('AB'));
        AddR(P, 3, '[Ä]', RidCode('Ä'));
        AddR(P, 4, '[]', RidCode(''));
        AddR(P, 5, '[1A]', RidCode('1A'));
        AddR(P, 6, '[_]', RidCode('_'));
        AddR(P, 7, '[A10]', RidCode('A10'));
        AddR(P, 8, '[10]', RidCode('10'));
        AddR(P, 9, '[B]', RidCode('B'));
        AddR(P, 10, '[É]', RidCode('É'));
        AddR(P, 11, '[1]', RidCode('1'));
        AddR(P, 12, '[A]', RidCode('A'));
        AddR(P, 13, '[-1]', RidCode('-1'));
        AddR(P, 14, '[A2]', RidCode('A2'));
        AddR(P, 15, '[11]', RidCode('11'));
        AddR(P, 16, '[Z]', RidCode('Z'));
        AddR(P, 17, '[.]', RidCode('.'));
        AddR(P, 18, '[2]', RidCode('2'));
        AddR(P, 19, '[AA]', RidCode('AA'));
        AddR(P, 20, '[A B]', RidCode('A B'));
        AddR(P, 21, '[A9]', RidCode('A9'));
        AddR(P, 22, '[100]', RidCode('100'));
        AddR(P, 23, '[ABCDEFGHIJ]', RidCode('ABCDEFGHIJ'));
        AddR(P, 24, '[A1]', RidCode('A1'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[],[.],[_],[1],[-1],[10],[100],[11],[1A],[2],[9],[A],[Ä],[A B],[A1],[A10],[A2],[A9],[AA],[AB],[ABCDEFGHIJ],[B],[É],[Z],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Integer_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-1', RidInt(-1));
        AddR(P, 2, '256', RidInt(256));
        AddR(P, 3, '-2', RidInt(-2));
        AddR(P, 4, '255', RidInt(255));
        AddR(P, 5, '-256', RidInt(-256));
        AddR(P, 6, '128', RidInt(128));
        AddR(P, 7, '-2147483647', RidInt(-2147483647));
        AddR(P, 8, '127', RidInt(127));
        AddR(P, 9, '2147483647', RidInt(2147483647));
        AddR(P, 10, '2', RidInt(2));
        AddR(P, 11, '65536', RidInt(65536));
        AddR(P, 12, '1', RidInt(1));
        AddR(P, 13, '65535', RidInt(65535));
        AddR(P, 14, '0', RidInt(0));
        AddR(P, 15, '257', RidInt(257));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0,65536,256,-256,1,-2147483647,257,2,127,128,-2,255,65535,2147483647,-1,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Integer_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-1', RidInt(-1));
        AddR(P, 2, '256', RidInt(256));
        AddR(P, 3, '-2', RidInt(-2));
        AddR(P, 4, '255', RidInt(255));
        AddR(P, 5, '-256', RidInt(-256));
        AddR(P, 6, '128', RidInt(128));
        AddR(P, 7, '-2147483647', RidInt(-2147483647));
        AddR(P, 8, '127', RidInt(127));
        AddR(P, 9, '2147483647', RidInt(2147483647));
        AddR(P, 10, '2', RidInt(2));
        AddR(P, 11, '65536', RidInt(65536));
        AddR(P, 12, '1', RidInt(1));
        AddR(P, 13, '65535', RidInt(65535));
        AddR(P, 14, '0', RidInt(0));
        AddR(P, 15, '257', RidInt(257));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '-2147483647,-256,-2,-1,0,1,2,127,128,255,256,257,65535,65536,2147483647,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_BigInteger_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '1L', RidBig(1L));
        AddR(P, 2, '0L', RidBig(0L));
        AddR(P, 3, '-1L', RidBig(-1L));
        AddR(P, 4, '-4294967296L', RidBig(-4294967296L));
        AddR(P, 5, '4294967296L', RidBig(4294967296L));
        AddR(P, 6, '4294967295L', RidBig(4294967295L));
        AddR(P, 7, '2147483647L', RidBig(2147483647L));
        AddR(P, 8, '256L', RidBig(256L));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0L,4294967296L,-4294967296L,256L,1L,2147483647L,4294967295L,-1L,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_BigInteger_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '1L', RidBig(1L));
        AddR(P, 2, '0L', RidBig(0L));
        AddR(P, 3, '-1L', RidBig(-1L));
        AddR(P, 4, '-4294967296L', RidBig(-4294967296L));
        AddR(P, 5, '4294967296L', RidBig(4294967296L));
        AddR(P, 6, '4294967295L', RidBig(4294967295L));
        AddR(P, 7, '2147483647L', RidBig(2147483647L));
        AddR(P, 8, '256L', RidBig(256L));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '-4294967296L,-1L,0L,1L,256L,2147483647L,4294967295L,4294967296L,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Text_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[abcdefghij]', RidText('abcdefghij'));
        AddR(P, 2, '[ä]', RidText('ä'));
        AddR(P, 3, '[_]', RidText('_'));
        AddR(P, 4, '[z]', RidText('z'));
        AddR(P, 5, '[Z]', RidText('Z'));
        AddR(P, 6, '[9]', RidText('9'));
        AddR(P, 7, '[10]', RidText('10'));
        AddR(P, 8, '[Aa]', RidText('Aa'));
        AddR(P, 9, '[aa]', RidText('aa'));
        AddR(P, 10, '[B]', RidText('B'));
        AddR(P, 11, '[b]', RidText('b'));
        AddR(P, 12, '[A]', RidText('A'));
        AddR(P, 13, '[a]', RidText('a'));
        AddR(P, 14, '[]', RidText(''));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[],[10],[9],[A],[Aa],[B],[Z],[_],[a],[aa],[abcdefghij],[b],[z],[ä],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Text_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[abcdefghij]', RidText('abcdefghij'));
        AddR(P, 2, '[ä]', RidText('ä'));
        AddR(P, 3, '[_]', RidText('_'));
        AddR(P, 4, '[z]', RidText('z'));
        AddR(P, 5, '[Z]', RidText('Z'));
        AddR(P, 6, '[9]', RidText('9'));
        AddR(P, 7, '[10]', RidText('10'));
        AddR(P, 8, '[Aa]', RidText('Aa'));
        AddR(P, 9, '[aa]', RidText('aa'));
        AddR(P, 10, '[B]', RidText('B'));
        AddR(P, 11, '[b]', RidText('b'));
        AddR(P, 12, '[A]', RidText('A'));
        AddR(P, 13, '[a]', RidText('a'));
        AddR(P, 14, '[]', RidText(''));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[],[_],[10],[9],[a],[A],[ä],[aa],[Aa],[abcdefghij],[b],[B],[z],[Z],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Composite_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'B/0', RidComp('B', 0));
        AddR(P, 2, 'A/1', RidComp('A', 1));
        AddR(P, 3, '9/0', RidComp('9', 0));
        AddR(P, 4, 'A/-1', RidComp('A', -1));
        AddR(P, 5, '/5', RidComp('', 5));
        AddR(P, 6, 'AA/0', RidComp('AA', 0));
        AddR(P, 7, 'A/2', RidComp('A', 2));
        AddR(P, 8, '10/0', RidComp('10', 0));
        AddR(P, 9, 'A/256', RidComp('A', 256));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '/5,9/0,10/0,A/256,A/1,A/2,A/-1,AA/0,B/0,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Composite_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'B/0', RidComp('B', 0));
        AddR(P, 2, 'A/1', RidComp('A', 1));
        AddR(P, 3, '9/0', RidComp('9', 0));
        AddR(P, 4, 'A/-1', RidComp('A', -1));
        AddR(P, 5, '/5', RidComp('', 5));
        AddR(P, 6, 'AA/0', RidComp('AA', 0));
        AddR(P, 7, 'A/2', RidComp('A', 2));
        AddR(P, 8, '10/0', RidComp('10', 0));
        AddR(P, 9, 'A/256', RidComp('A', 256));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '/5,10/0,9/0,A/-1,A/1,A/2,A/256,AA/0,B/0,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Guid_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'b03', RidGuid('{00000001-0000-0000-0000-000000000000}'));
        AddR(P, 2, 'b10', RidGuid('{00000000-0000-0000-0000-010000000000}'));
        AddR(P, 3, 'b01', RidGuid('{00010000-0000-0000-0000-000000000000}'));
        AddR(P, 4, 'b08', RidGuid('{00000000-0000-0000-0100-000000000000}'));
        AddR(P, 5, 'b15', RidGuid('{00000000-0000-0000-0000-000000000001}'));
        AddR(P, 6, 'b06', RidGuid('{00000000-0000-0100-0000-000000000000}'));
        AddR(P, 7, 'b13', RidGuid('{00000000-0000-0000-0000-000000010000}'));
        AddR(P, 8, 'b04', RidGuid('{00000000-0100-0000-0000-000000000000}'));
        AddR(P, 9, 'b11', RidGuid('{00000000-0000-0000-0000-000100000000}'));
        AddR(P, 10, 'b02', RidGuid('{00000100-0000-0000-0000-000000000000}'));
        AddR(P, 11, 'b09', RidGuid('{00000000-0000-0000-0001-000000000000}'));
        AddR(P, 12, 'b00', RidGuid('{01000000-0000-0000-0000-000000000000}'));
        AddR(P, 13, 'b07', RidGuid('{00000000-0000-0001-0000-000000000000}'));
        AddR(P, 14, 'b14', RidGuid('{00000000-0000-0000-0000-000000000100}'));
        AddR(P, 15, 'b05', RidGuid('{00000000-0001-0000-0000-000000000000}'));
        AddR(P, 16, 'b12', RidGuid('{00000000-0000-0000-0000-000001000000}'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b15,b14,b13,b12,b11,b10,b09,b08,b06,b07,b04,b05,b00,b01,b02,b03,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Guid_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'b03', RidGuid('{00000001-0000-0000-0000-000000000000}'));
        AddR(P, 2, 'b10', RidGuid('{00000000-0000-0000-0000-010000000000}'));
        AddR(P, 3, 'b01', RidGuid('{00010000-0000-0000-0000-000000000000}'));
        AddR(P, 4, 'b08', RidGuid('{00000000-0000-0000-0100-000000000000}'));
        AddR(P, 5, 'b15', RidGuid('{00000000-0000-0000-0000-000000000001}'));
        AddR(P, 6, 'b06', RidGuid('{00000000-0000-0100-0000-000000000000}'));
        AddR(P, 7, 'b13', RidGuid('{00000000-0000-0000-0000-000000010000}'));
        AddR(P, 8, 'b04', RidGuid('{00000000-0100-0000-0000-000000000000}'));
        AddR(P, 9, 'b11', RidGuid('{00000000-0000-0000-0000-000100000000}'));
        AddR(P, 10, 'b02', RidGuid('{00000100-0000-0000-0000-000000000000}'));
        AddR(P, 11, 'b09', RidGuid('{00000000-0000-0000-0001-000000000000}'));
        AddR(P, 12, 'b00', RidGuid('{01000000-0000-0000-0000-000000000000}'));
        AddR(P, 13, 'b07', RidGuid('{00000000-0000-0001-0000-000000000000}'));
        AddR(P, 14, 'b14', RidGuid('{00000000-0000-0000-0000-000000000100}'));
        AddR(P, 15, 'b05', RidGuid('{00000000-0001-0000-0000-000000000000}'));
        AddR(P, 16, 'b12', RidGuid('{00000000-0000-0000-0000-000001000000}'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b00,b01,b02,b03,b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Tables_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'text', RidText('A'));
        AddR(P, 2, 'big', RidBig(1L));
        AddR(P, 3, 'int', RidInt(1));
        AddR(P, 4, 'code', RidCode('A'));
        AddR(P, 5, 'blank', Blank());
        AddR(P, 6, 'high', RidHigh(1));
        AddR(P, 7, 'low', RidLow(1));
        AddR(P, 8, 'comp', RidComp('A', 1));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'blank,high,code,int,big,text,comp,low,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Tables_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'text', RidText('A'));
        AddR(P, 2, 'big', RidBig(1L));
        AddR(P, 3, 'int', RidInt(1));
        AddR(P, 4, 'code', RidCode('A'));
        AddR(P, 5, 'blank', Blank());
        AddR(P, 6, 'high', RidHigh(1));
        AddR(P, 7, 'low', RidLow(1));
        AddR(P, 8, 'comp', RidComp('A', 1));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'blank,code,int,big,text,comp,low,high,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_CodeDigits_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[01]', RidCode('01'));
        AddR(P, 2, '[007]', RidCode('007'));
        AddR(P, 3, '[+1]', RidCode('+1'));
        AddR(P, 4, '[00]', RidCode('00'));
        AddR(P, 5, '[7]', RidCode('7'));
        AddR(P, 6, '[-1]', RidCode('-1'));
        AddR(P, 7, '[0]', RidCode('0'));
        AddR(P, 8, '[10]', RidCode('10'));
        AddR(P, 9, '[00000000000000000001]', RidCode('00000000000000000001'));
        AddR(P, 10, '[]', RidCode(''));
        AddR(P, 11, '[2]', RidCode('2'));
        AddR(P, 12, '[99999999999999999999]', RidCode('99999999999999999999'));
        AddR(P, 13, '[A]', RidCode('A'));
        AddR(P, 14, '[1]', RidCode('1'));
        AddR(P, 15, '[9999999999]', RidCode('9999999999'));
        AddR(P, 16, '[1A]', RidCode('1A'));
        AddR(P, 17, '[010]', RidCode('010'));
        AddR(P, 18, '[2147483648]', RidCode('2147483648'));
        AddR(P, 19, '[-0]', RidCode('-0'));
        AddR(P, 20, '[001]', RidCode('001'));
        AddR(P, 21, '[2147483647]', RidCode('2147483647'));
        AddR(P, 22, '[1.5]', RidCode('1.5'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[],[0],[1],[2],[7],[00],[01],[10],[001],[007],[010],[2147483647],[2147483648],[9999999999],[00000000000000000001],[99999999999999999999],[+1],[-0],[-1],[1.5],[1A],[A],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_CodeDigits_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[01]', RidCode('01'));
        AddR(P, 2, '[007]', RidCode('007'));
        AddR(P, 3, '[+1]', RidCode('+1'));
        AddR(P, 4, '[00]', RidCode('00'));
        AddR(P, 5, '[7]', RidCode('7'));
        AddR(P, 6, '[-1]', RidCode('-1'));
        AddR(P, 7, '[0]', RidCode('0'));
        AddR(P, 8, '[10]', RidCode('10'));
        AddR(P, 9, '[00000000000000000001]', RidCode('00000000000000000001'));
        AddR(P, 10, '[]', RidCode(''));
        AddR(P, 11, '[2]', RidCode('2'));
        AddR(P, 12, '[99999999999999999999]', RidCode('99999999999999999999'));
        AddR(P, 13, '[A]', RidCode('A'));
        AddR(P, 14, '[1]', RidCode('1'));
        AddR(P, 15, '[9999999999]', RidCode('9999999999'));
        AddR(P, 16, '[1A]', RidCode('1A'));
        AddR(P, 17, '[010]', RidCode('010'));
        AddR(P, 18, '[2147483648]', RidCode('2147483648'));
        AddR(P, 19, '[-0]', RidCode('-0'));
        AddR(P, 20, '[001]', RidCode('001'));
        AddR(P, 21, '[2147483647]', RidCode('2147483647'));
        AddR(P, 22, '[1.5]', RidCode('1.5'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[],[+1],[0],[-0],[00],[00000000000000000001],[001],[007],[01],[010],[1],[-1],[1.5],[10],[1A],[2],[2147483647],[2147483648],[7],[9999999999],[99999999999999999999],[A],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_CodeUnicode_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[Ł]', RidCode('Ł'));
        AddR(P, 2, '[Aÿ]', RidCode('Aÿ'));
        AddR(P, 3, '[ÿ]', RidCode('ÿ'));
        AddR(P, 4, '[中]', RidCode('中'));
        AddR(P, 5, '[Ω]', RidCode('Ω'));
        AddR(P, 6, '[！]', RidCode('！'));
        AddR(P, 7, '[Я]', RidCode('Я'));
        AddR(P, 8, '[A]', RidCode('A'));
        AddR(P, 9, '[€]', RidCode('€'));
        AddR(P, 10, '[Z]', RidCode('Z'));
        AddR(P, 11, '[AĀ]', RidCode('AĀ'));
        AddR(P, 12, '[Ā]', RidCode('Ā'));
        AddR(P, 13, '[AA]', RidCode('AA'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[Ā],[！],[中],[Я],[A],[AĀ],[AA],[Aÿ],[Ł],[Z],[ÿ],[Ω],[€],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_CodeUnicode_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[Ł]', RidCode('Ł'));
        AddR(P, 2, '[Aÿ]', RidCode('Aÿ'));
        AddR(P, 3, '[ÿ]', RidCode('ÿ'));
        AddR(P, 4, '[中]', RidCode('中'));
        AddR(P, 5, '[Ω]', RidCode('Ω'));
        AddR(P, 6, '[！]', RidCode('！'));
        AddR(P, 7, '[Я]', RidCode('Я'));
        AddR(P, 8, '[A]', RidCode('A'));
        AddR(P, 9, '[€]', RidCode('€'));
        AddR(P, 10, '[Z]', RidCode('Z'));
        AddR(P, 11, '[AĀ]', RidCode('AĀ'));
        AddR(P, 12, '[Ā]', RidCode('Ā'));
        AddR(P, 13, '[AA]', RidCode('AA'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[！],[€],[A],[Ā],[AA],[AĀ],[Aÿ],[Ł],[ÿ],[Z],[Ω],[Я],[中],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_TextUnicode_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[Ł]', RidText('Ł'));
        AddR(P, 2, '[Aÿ]', RidText('Aÿ'));
        AddR(P, 3, '[ÿ]', RidText('ÿ'));
        AddR(P, 4, '[中]', RidText('中'));
        AddR(P, 5, '[Ω]', RidText('Ω'));
        AddR(P, 6, '[！]', RidText('！'));
        AddR(P, 7, '[Я]', RidText('Я'));
        AddR(P, 8, '[A]', RidText('A'));
        AddR(P, 9, '[€]', RidText('€'));
        AddR(P, 10, '[Z]', RidText('Z'));
        AddR(P, 11, '[AĀ]', RidText('AĀ'));
        AddR(P, 12, '[Ā]', RidText('Ā'));
        AddR(P, 13, '[AA]', RidText('AA'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[Ā],[！],[中],[Я],[A],[AĀ],[AA],[Aÿ],[Ł],[Z],[Ω],[€],[ÿ],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_TextUnicode_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '[Ł]', RidText('Ł'));
        AddR(P, 2, '[Aÿ]', RidText('Aÿ'));
        AddR(P, 3, '[ÿ]', RidText('ÿ'));
        AddR(P, 4, '[中]', RidText('中'));
        AddR(P, 5, '[Ω]', RidText('Ω'));
        AddR(P, 6, '[！]', RidText('！'));
        AddR(P, 7, '[Я]', RidText('Я'));
        AddR(P, 8, '[A]', RidText('A'));
        AddR(P, 9, '[€]', RidText('€'));
        AddR(P, 10, '[Z]', RidText('Z'));
        AddR(P, 11, '[AĀ]', RidText('AĀ'));
        AddR(P, 12, '[Ā]', RidText('Ā'));
        AddR(P, 13, '[AA]', RidText('AA'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '[！],[€],[A],[Ā],[AA],[AĀ],[Aÿ],[Ł],[ÿ],[Z],[Ω],[Я],[中],');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Option_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '3', RidOpt(3));
        AddR(P, 2, '2', RidOpt(2));
        AddR(P, 3, '1', RidOpt(1));
        AddR(P, 4, '0', RidOpt(0));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0,1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Option_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '3', RidOpt(3));
        AddR(P, 2, '2', RidOpt(2));
        AddR(P, 3, '1', RidOpt(1));
        AddR(P, 4, '0', RidOpt(0));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0,1,2,3,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Boolean_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'false', RidBool(false));
        AddR(P, 2, 'true', RidBool(true));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'false,true,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Boolean_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'false', RidBool(false));
        AddR(P, 2, 'true', RidBool(true));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'false,true,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Date_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '19991231D', RidDate(19991231D));
        AddR(P, 2, '0D', RidDate(0D));
        AddR(P, 3, '20260201D', RidDate(20260201D));
        AddR(P, 4, '20000101D', RidDate(20000101D));
        AddR(P, 5, '17530101D', RidDate(17530101D));
        AddR(P, 6, '20270101D', RidDate(20270101D));
        AddR(P, 7, '20260101D', RidDate(20260101D));
        AddR(P, 8, '19000101D', RidDate(19000101D));
        AddR(P, 9, '99991231D', RidDate(99991231D));
        AddR(P, 10, '20260102D', RidDate(20260102D));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0D,20260101D,17530101D,20260102D,20260201D,99991231D,19000101D,19991231D,20000101D,20270101D,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Date_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '19991231D', RidDate(19991231D));
        AddR(P, 2, '0D', RidDate(0D));
        AddR(P, 3, '20260201D', RidDate(20260201D));
        AddR(P, 4, '20000101D', RidDate(20000101D));
        AddR(P, 5, '17530101D', RidDate(17530101D));
        AddR(P, 6, '20270101D', RidDate(20270101D));
        AddR(P, 7, '20260101D', RidDate(20260101D));
        AddR(P, 8, '19000101D', RidDate(19000101D));
        AddR(P, 9, '99991231D', RidDate(99991231D));
        AddR(P, 10, '20260102D', RidDate(20260102D));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0D,17530101D,19000101D,19991231D,20000101D,20260101D,20260102D,20260201D,20270101D,99991231D,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Time_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '000001T', RidTime(000001T));
        AddR(P, 2, '000000.256T', RidTime(000000.256T));
        AddR(P, 3, '000000.001T', RidTime(000000.001T));
        AddR(P, 4, '0T', RidTime(0T));
        AddR(P, 5, '235959.999T', RidTime(235959.999T));
        AddR(P, 6, '120000T', RidTime(120000T));
        AddR(P, 7, '010000T', RidTime(010000T));
        AddR(P, 8, '000100T', RidTime(000100T));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0T,235959.999T,000000.256T,120000T,000000.001T,000100T,010000T,000001T,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Time_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '000001T', RidTime(000001T));
        AddR(P, 2, '000000.256T', RidTime(000000.256T));
        AddR(P, 3, '000000.001T', RidTime(000000.001T));
        AddR(P, 4, '0T', RidTime(0T));
        AddR(P, 5, '235959.999T', RidTime(235959.999T));
        AddR(P, 6, '120000T', RidTime(120000T));
        AddR(P, 7, '010000T', RidTime(010000T));
        AddR(P, 8, '000100T', RidTime(000100T));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0T,000000.001T,000000.256T,000001T,000100T,010000T,120000T,235959.999T,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_DateTime_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '20260101D', RidDT(CreateDateTime(20260101D, 120000T)));
        AddR(P, 2, '19991231D', RidDT(CreateDateTime(19991231D, 120000T)));
        AddR(P, 3, 'blank', RidDT(0DT));
        AddR(P, 4, '20270101D', RidDT(CreateDateTime(20270101D, 120000T)));
        AddR(P, 5, '20260102D', RidDT(CreateDateTime(20260102D, 120000T)));
        AddR(P, 6, '20000101D', RidDT(CreateDateTime(20000101D, 120000T)));
        AddR(P, 7, '19000101D', RidDT(CreateDateTime(19000101D, 120000T)));
        AddR(P, 8, '99991231D', RidDT(CreateDateTime(99991231D, 120000T)));
        AddR(P, 9, '20260201D', RidDT(CreateDateTime(20260201D, 120000T)));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'blank,99991231D,20260101D,20000101D,20260201D,20270101D,19000101D,20260102D,19991231D,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_DateTime_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '20260101D', RidDT(CreateDateTime(20260101D, 120000T)));
        AddR(P, 2, '19991231D', RidDT(CreateDateTime(19991231D, 120000T)));
        AddR(P, 3, 'blank', RidDT(0DT));
        AddR(P, 4, '20270101D', RidDT(CreateDateTime(20270101D, 120000T)));
        AddR(P, 5, '20260102D', RidDT(CreateDateTime(20260102D, 120000T)));
        AddR(P, 6, '20000101D', RidDT(CreateDateTime(20000101D, 120000T)));
        AddR(P, 7, '19000101D', RidDT(CreateDateTime(19000101D, 120000T)));
        AddR(P, 8, '99991231D', RidDT(CreateDateTime(99991231D, 120000T)));
        AddR(P, 9, '20260201D', RidDT(CreateDateTime(20260201D, 120000T)));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'blank,19000101D,19991231D,20000101D,20260101D,20260102D,20260201D,20270101D,99991231D,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Decimal_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-0.5', RidDec(-0.5));
        AddR(P, 2, '100', RidDec(100));
        AddR(P, 3, '-1', RidDec(-1));
        AddR(P, 4, '10', RidDec(10));
        AddR(P, 5, '-2', RidDec(-2));
        AddR(P, 6, '2', RidDec(2));
        AddR(P, 7, '-100.5', RidDec(-100.5));
        AddR(P, 8, '1.5', RidDec(1.5));
        AddR(P, 9, '1000000000000.0', RidDec(1000000000000.0));
        AddR(P, 10, '1', RidDec(1));
        AddR(P, 11, '0.000001', RidDec(0.000001));
        AddR(P, 12, '0.5', RidDec(0.5));
        AddR(P, 13, '256', RidDec(256));
        AddR(P, 14, '0', RidDec(0));
        AddR(P, 15, '255', RidDec(255));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0,0.000001,0.5,1,1.5,2,10,100,255,256,1000000000000.0,-0.5,-1,-2,-100.5,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Decimal_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-0.5', RidDec(-0.5));
        AddR(P, 2, '100', RidDec(100));
        AddR(P, 3, '-1', RidDec(-1));
        AddR(P, 4, '10', RidDec(10));
        AddR(P, 5, '-2', RidDec(-2));
        AddR(P, 6, '2', RidDec(2));
        AddR(P, 7, '-100.5', RidDec(-100.5));
        AddR(P, 8, '1.5', RidDec(1.5));
        AddR(P, 9, '1000000000000.0', RidDec(1000000000000.0));
        AddR(P, 10, '1', RidDec(1));
        AddR(P, 11, '0.000001', RidDec(0.000001));
        AddR(P, 12, '0.5', RidDec(0.5));
        AddR(P, 13, '256', RidDec(256));
        AddR(P, 14, '0', RidDec(0));
        AddR(P, 15, '255', RidDec(255));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '-100.5,-2,-1,-0.5,0,0.000001,0.5,1,1.5,2,10,100,255,256,1000000000000.0,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_FilterGreater_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddG(P, 2, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddG(P, 3, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddG(P, 4, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddG(P, 5, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddG(P, 6, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddG(P, 7, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddG(P, 8, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddG(P, 9, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddG(P, 10, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddG(P, 11, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddG(P, 12, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddG(P, 13, 'b12', '{00000000-0000-0000-0000-000001000000}');
        AddG(P, 14, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddG(P, 15, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddG(P, 16, 'b15', '{00000000-0000-0000-0000-000000000001}');
        P.SetFilter(G, '>%1', GuidOf('{00000001-0000-0000-0000-000000000000}'));
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_FilterRange_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddG(P, 2, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddG(P, 3, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddG(P, 4, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddG(P, 5, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddG(P, 6, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddG(P, 7, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddG(P, 8, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddG(P, 9, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddG(P, 10, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddG(P, 11, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddG(P, 12, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddG(P, 13, 'b12', '{00000000-0000-0000-0000-000001000000}');
        AddG(P, 14, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddG(P, 15, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddG(P, 16, 'b15', '{00000000-0000-0000-0000-000000000001}');
        P.SetRange(G, GuidOf('{00000000-0000-0100-0000-000000000000}'), GuidOf('{00000000-0000-0000-0000-000001000000}'));
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b06,b07,b09,b08,b15,b14,b13,b12,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_FilterGreater_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-2147483647', RidInt(-2147483647));
        AddR(P, 2, '-256', RidInt(-256));
        AddR(P, 3, '-2', RidInt(-2));
        AddR(P, 4, '-1', RidInt(-1));
        AddR(P, 5, '0', RidInt(0));
        AddR(P, 6, '1', RidInt(1));
        AddR(P, 7, '2', RidInt(2));
        AddR(P, 8, '127', RidInt(127));
        AddR(P, 9, '128', RidInt(128));
        AddR(P, 10, '255', RidInt(255));
        AddR(P, 11, '256', RidInt(256));
        AddR(P, 12, '257', RidInt(257));
        AddR(P, 13, '65535', RidInt(65535));
        AddR(P, 14, '65536', RidInt(65536));
        AddR(P, 15, '2147483647', RidInt(2147483647));
        P.SetFilter(R, '>%1', RidInt(255));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '65535,2147483647,-1,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_FilterRange_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-2147483647', RidInt(-2147483647));
        AddR(P, 2, '-256', RidInt(-256));
        AddR(P, 3, '-2', RidInt(-2));
        AddR(P, 4, '-1', RidInt(-1));
        AddR(P, 5, '0', RidInt(0));
        AddR(P, 6, '1', RidInt(1));
        AddR(P, 7, '2', RidInt(2));
        AddR(P, 8, '127', RidInt(127));
        AddR(P, 9, '128', RidInt(128));
        AddR(P, 10, '255', RidInt(255));
        AddR(P, 11, '256', RidInt(256));
        AddR(P, 12, '257', RidInt(257));
        AddR(P, 13, '65535', RidInt(65535));
        AddR(P, 14, '65536', RidInt(65536));
        AddR(P, 15, '2147483647', RidInt(2147483647));
        P.SetRange(R, RidInt(1), RidInt(127));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '1,-2147483647,257,2,127,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_FilterGreater_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddG(P, 2, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddG(P, 3, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddG(P, 4, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddG(P, 5, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddG(P, 6, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddG(P, 7, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddG(P, 8, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddG(P, 9, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddG(P, 10, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddG(P, 11, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddG(P, 12, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddG(P, 13, 'b12', '{00000000-0000-0000-0000-000001000000}');
        AddG(P, 14, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddG(P, 15, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddG(P, 16, 'b15', '{00000000-0000-0000-0000-000000000001}');
        P.SetFilter(G, '>%1', GuidOf('{00000001-0000-0000-0000-000000000000}'));
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_FilterRange_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b00', '{01000000-0000-0000-0000-000000000000}');
        AddG(P, 2, 'b01', '{00010000-0000-0000-0000-000000000000}');
        AddG(P, 3, 'b02', '{00000100-0000-0000-0000-000000000000}');
        AddG(P, 4, 'b03', '{00000001-0000-0000-0000-000000000000}');
        AddG(P, 5, 'b04', '{00000000-0100-0000-0000-000000000000}');
        AddG(P, 6, 'b05', '{00000000-0001-0000-0000-000000000000}');
        AddG(P, 7, 'b06', '{00000000-0000-0100-0000-000000000000}');
        AddG(P, 8, 'b07', '{00000000-0000-0001-0000-000000000000}');
        AddG(P, 9, 'b08', '{00000000-0000-0000-0100-000000000000}');
        AddG(P, 10, 'b09', '{00000000-0000-0000-0001-000000000000}');
        AddG(P, 11, 'b10', '{00000000-0000-0000-0000-010000000000}');
        AddG(P, 12, 'b11', '{00000000-0000-0000-0000-000100000000}');
        AddG(P, 13, 'b12', '{00000000-0000-0000-0000-000001000000}');
        AddG(P, 14, 'b13', '{00000000-0000-0000-0000-000000010000}');
        AddG(P, 15, 'b14', '{00000000-0000-0000-0000-000000000100}');
        AddG(P, 16, 'b15', '{00000000-0000-0000-0000-000000000001}');
        P.SetRange(G, GuidOf('{00000000-0000-0100-0000-000000000000}'), GuidOf('{00000000-0000-0000-0000-000001000000}'));
        P.SetCurrentKey(G);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', 'b06,b07,b09,b08,b15,b14,b13,b12,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_FilterGreater_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-2147483647', RidInt(-2147483647));
        AddR(P, 2, '-256', RidInt(-256));
        AddR(P, 3, '-2', RidInt(-2));
        AddR(P, 4, '-1', RidInt(-1));
        AddR(P, 5, '0', RidInt(0));
        AddR(P, 6, '1', RidInt(1));
        AddR(P, 7, '2', RidInt(2));
        AddR(P, 8, '127', RidInt(127));
        AddR(P, 9, '128', RidInt(128));
        AddR(P, 10, '255', RidInt(255));
        AddR(P, 11, '256', RidInt(256));
        AddR(P, 12, '257', RidInt(257));
        AddR(P, 13, '65535', RidInt(65535));
        AddR(P, 14, '65536', RidInt(65536));
        AddR(P, 15, '2147483647', RidInt(2147483647));
        P.SetFilter(R, '>%1', RidInt(255));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '256,257,65535,65536,2147483647,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_FilterRange_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-2147483647', RidInt(-2147483647));
        AddR(P, 2, '-256', RidInt(-256));
        AddR(P, 3, '-2', RidInt(-2));
        AddR(P, 4, '-1', RidInt(-1));
        AddR(P, 5, '0', RidInt(0));
        AddR(P, 6, '1', RidInt(1));
        AddR(P, 7, '2', RidInt(2));
        AddR(P, 8, '127', RidInt(127));
        AddR(P, 9, '128', RidInt(128));
        AddR(P, 10, '255', RidInt(255));
        AddR(P, 11, '256', RidInt(256));
        AddR(P, 12, '257', RidInt(257));
        AddR(P, 13, '65535', RidInt(65535));
        AddR(P, 14, '65536', RidInt(65536));
        AddR(P, 15, '2147483647', RidInt(2147483647));
        P.SetRange(R, RidInt(1), RidInt(127));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '1,2,127,');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Operators()
    var
        G: array[16] of Guid;
        I: Integer;
        J: Integer;
        N: Integer;
        T: Text;
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Evaluate(G[1], '01000000-0000-0000-0000-000000000000');
        Evaluate(G[2], '00010000-0000-0000-0000-000000000000');
        Evaluate(G[3], '00000100-0000-0000-0000-000000000000');
        Evaluate(G[4], '00000001-0000-0000-0000-000000000000');
        Evaluate(G[5], '00000000-0100-0000-0000-000000000000');
        Evaluate(G[6], '00000000-0001-0000-0000-000000000000');
        Evaluate(G[7], '00000000-0000-0100-0000-000000000000');
        Evaluate(G[8], '00000000-0000-0001-0000-000000000000');
        Evaluate(G[9], '00000000-0000-0000-0100-000000000000');
        Evaluate(G[10], '00000000-0000-0000-0001-000000000000');
        Evaluate(G[11], '00000000-0000-0000-0000-010000000000');
        Evaluate(G[12], '00000000-0000-0000-0000-000100000000');
        Evaluate(G[13], '00000000-0000-0000-0000-000001000000');
        Evaluate(G[14], '00000000-0000-0000-0000-000000010000');
        Evaluate(G[15], '00000000-0000-0000-0000-000000000100');
        Evaluate(G[16], '00000000-0000-0000-0000-000000000001');
        T := '';
        for I := 1 to 16 do begin
            N := 0;
            for J := 1 to 16 do
                if G[J] < G[I] then
                    N += 1;
            T += Format(N) + ',';
        end;
        S += 'less=' + T + ' ; ';
        T := '';
        for I := 1 to 16 do begin
            N := 0;
            for J := 1 to 16 do
                if G[J] >= G[I] then
                    N += 1;
            T += Format(N) + ',';
        end;
        S += 'greater or equal=' + T + ' ; ';
        Observer.Observe('all', S);
        Observer.Expect('all', 'less=15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0, ; greater or equal=1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16, ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_Query()
    var
        P: Record "WB6 Ord";
        Q: Query "WB6 Ord Query";
        G4: Guid;
        T: Text;
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddG(P, 1, 'b00', '01000000-0000-0000-0000-000000000000');
        AddG(P, 2, 'b01', '00010000-0000-0000-0000-000000000000');
        AddG(P, 3, 'b02', '00000100-0000-0000-0000-000000000000');
        AddG(P, 4, 'b03', '00000001-0000-0000-0000-000000000000');
        AddG(P, 5, 'b04', '00000000-0100-0000-0000-000000000000');
        AddG(P, 6, 'b05', '00000000-0001-0000-0000-000000000000');
        AddG(P, 7, 'b06', '00000000-0000-0100-0000-000000000000');
        AddG(P, 8, 'b07', '00000000-0000-0001-0000-000000000000');
        AddG(P, 9, 'b08', '00000000-0000-0000-0100-000000000000');
        AddG(P, 10, 'b09', '00000000-0000-0000-0001-000000000000');
        AddG(P, 11, 'b10', '00000000-0000-0000-0000-010000000000');
        AddG(P, 12, 'b11', '00000000-0000-0000-0000-000100000000');
        AddG(P, 13, 'b12', '00000000-0000-0000-0000-000001000000');
        AddG(P, 14, 'b13', '00000000-0000-0000-0000-000000010000');
        AddG(P, 15, 'b14', '00000000-0000-0000-0000-000000000100');
        AddG(P, 16, 'b15', '00000000-0000-0000-0000-000000000001');
        Evaluate(G4, '00000000-0100-0000-0000-000000000000');
        T := '';
        Q.Open();
        while Q.Read() do
            T += Q.L + ',';
        S += 'query order=' + T + ' ; ';
        T := '';
        Q.SetFilter(G, '>%1', G4);
        Q.Open();
        while Q.Read() do
            T += Q.L + ',';
        S += 'query filter=' + T + ' ; ';
        Observer.Observe('all', S);
        Observer.Expect('all', 'query order=b00,b01,b02,b03,b04,b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10, ; query filter=b05,b06,b07,b09,b08,b15,b14,b13,b12,b11,b10, ; ');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Date_ByteWrap()
    var
        P: Record "WB6 Ord";
        I: Integer;
        T: Text;
        Big: BigInteger;
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Big := 1;
        P.DeleteAll();
        for I := 0 to 127 do
            AddR(P, I + 1, Format(I, 0, 9), RidDate(20260101D + I * 1));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte0=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 255 do
            AddR(P, I + 1, Format(I, 0, 9), RidDate(20260101D + I * 128));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte1=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 79 do
            AddR(P, I + 1, Format(I, 0, 9), RidDate(20260101D + I * 32768));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte2=' + T + ' ; ';
        Observer.Observe('all', S);
        Observer.Expect('all', 'byte0=114 113 112 ; byte1=107 106 105 ; byte2=0 79 78 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_DateTime_ByteWrap()
    var
        P: Record "WB6 Ord";
        I: Integer;
        T: Text;
        Big: BigInteger;
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Big := 1;
        P.DeleteAll();
        for I := 0 to 255 do
            AddR(P, I + 1, Format(I, 0, 9), RidDT(CreateDateTime(20260101D, 0T) + Big * I * 1));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte0=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 255 do
            AddR(P, I + 1, Format(I, 0, 9), RidDT(CreateDateTime(20260101D, 0T) + Big * I * 256));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte1=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 255 do
            AddR(P, I + 1, Format(I, 0, 9), RidDT(CreateDateTime(20260101D, 0T) + Big * I * 65536));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte2=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 255 do
            AddR(P, I + 1, Format(I, 0, 9), RidDT(CreateDateTime(20260101D, 0T) + Big * I * 16777216));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte3=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 39 do
            AddR(P, I + 1, Format(I, 0, 9), RidDT(CreateDateTime(20260101D, 0T) + Big * I * 4294967296L));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte4=' + T + ' ; ';
        P.DeleteAll();
        for I := 0 to 3 do
            AddR(P, I + 1, Format(I, 0, 9), RidDT(CreateDateTime(20260101D, 0T) + Big * I * 1099511627776L));
        P.SetCurrentKey(R);
        P.FindFirst();
        T := P.L;
        P.FindLast();
        T += ' ' + P.L;
        P.Next(-1);
        T += ' ' + P.L;
        S += 'byte5=' + T + ' ; ';
        Observer.Observe('all', S);
        Observer.Expect('all', 'byte0=255 254 253 ; byte1=248 247 246 ; byte2=33 32 31 ; byte3=27 26 25 ; byte4=0 39 38 ; byte5=0 3 2 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Date_Closing()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '0D', RidDate(0D));
        AddR(P, 2, 'C20260102D', RidDate(ClosingDate(20260102D)));
        AddR(P, 3, 'C20260101D', RidDate(ClosingDate(20260101D)));
        AddR(P, 4, '20260103D', RidDate(20260103D));
        AddR(P, 5, '17530101D', RidDate(17530101D));
        AddR(P, 6, '20260101D', RidDate(20260101D));
        AddR(P, 7, '17530102D', RidDate(17530102D));
        AddR(P, 8, 'C20251231D', RidDate(ClosingDate(20251231D)));
        AddR(P, 9, '20260102D', RidDate(20260102D));
        AddR(P, 10, '20251231D', RidDate(20251231D));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0D,20251231D,C20251231D,20260101D,C20260101D,17530101D,20260102D,C20260102D,17530102D,20260103D,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Decimal_More_Stored()
    var
        P: Record "WB6 Ord";
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, '-0.01', RidDec(-0.01));
        AddR(P, 2, '123456.789', RidDec(123456.789));
        AddR(P, 3, '15', RidDec(15));
        AddR(P, 4, '65535', RidDec(65535));
        AddR(P, 5, '3', RidDec(3));
        AddR(P, 6, '999999999999.99', RidDec(999999999999.99));
        AddR(P, 7, '0.1', RidDec(0.1));
        AddR(P, 8, '-16', RidDec(-16));
        AddR(P, 9, '-17', RidDec(-17));
        AddR(P, 10, '4096', RidDec(4096));
        AddR(P, 11, '-4294967296.0', RidDec(-4294967296.0));
        AddR(P, 12, '12', RidDec(12));
        AddR(P, 13, '8', RidDec(8));
        AddR(P, 14, '128', RidDec(128));
        AddR(P, 15, '4294967295.0', RidDec(4294967295.0));
        AddR(P, 16, '-3', RidDec(-3));
        AddR(P, 17, '1024', RidDec(1024));
        AddR(P, 18, '-999999999999.99', RidDec(-999999999999.99));
        AddR(P, 19, '9', RidDec(9));
        AddR(P, 20, '-99.99', RidDec(-99.99));
        AddR(P, 21, '129', RidDec(129));
        AddR(P, 22, '65536', RidDec(65536));
        AddR(P, 23, '0', RidDec(0));
        AddR(P, 24, '-7', RidDec(-7));
        AddR(P, 25, '16', RidDec(16));
        AddR(P, 26, '-128', RidDec(-128));
        AddR(P, 27, '99999999999.0', RidDec(99999999999.0));
        AddR(P, 28, '0.01', RidDec(0.01));
        AddR(P, 29, '1000', RidDec(1000));
        AddR(P, 30, '-0.1', RidDec(-0.1));
        AddR(P, 31, '4095.5', RidDec(4095.5));
        AddR(P, 32, '99.99', RidDec(99.99));
        AddR(P, 33, '7', RidDec(7));
        AddR(P, 34, '0.99', RidDec(0.99));
        AddR(P, 35, '-65536', RidDec(-65536));
        AddR(P, 36, '-123456.789', RidDec(-123456.789));
        AddR(P, 37, '127', RidDec(127));
        AddR(P, 38, '1', RidDec(1));
        AddR(P, 39, '4294967296.0', RidDec(4294967296.0));
        AddR(P, 40, '4294967297.0', RidDec(4294967297.0));
        AddR(P, 41, '1.000001', RidDec(1.000001));
        AddR(P, 42, '0.11', RidDec(0.11));
        AddR(P, 43, '17', RidDec(17));
        AddR(P, 44, '-0.99', RidDec(-0.99));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '0,0.01,0.1,0.11,0.99,1,3,7,8,9,1.000001,12,15,16,17,99.99,127,128,129,1000,1024,4096,4095.5,65535,65536,123456.789,4294967295.0,4294967296.0,4294967297.0,99999999999.0,999999999999.99,-0.01,-0.1,-0.99,-3,-7,-16,-17,-99.99,-128,-65536,-123456.789,-4294967296.0,-999999999999.99,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Text_More_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'a_b', RidText('a_b'));
        AddR(P, 2, 'co-op', RidText('co-op'));
        AddR(P, 3, 'a-b', RidText('a-b'));
        AddR(P, 4, 'ß', RidText('ß'));
        AddR(P, 5, 'É', RidText('É'));
        AddR(P, 6, 'ac', RidText('ac'));
        AddR(P, 7, 'Ab', RidText('Ab'));
        AddR(P, 8, 'é', RidText('é'));
        AddR(P, 9, 'ab', RidText('ab'));
        AddR(P, 10, '-a', RidText('-a'));
        AddR(P, 11, '(a)', RidText('(a)'));
        AddR(P, 12, 'aB', RidText('aB'));
        AddR(P, 13, 'e', RidText('e'));
        AddR(P, 14, '$a', RidText('$a'));
        AddR(P, 15, 'co op', RidText('co op'));
        AddR(P, 16, 'a10', RidText('a10'));
        AddR(P, 17, 'a b', RidText('a b'));
        AddR(P, 18, 'a1', RidText('a1'));
        AddR(P, 19, 'a', RidText('a'));
        AddR(P, 20, 'coop', RidText('coop'));
        AddR(P, 21, 'A', RidText('A'));
        AddR(P, 22, 'a.b', RidText('a.b'));
        AddR(P, 23, 'f', RidText('f'));
        AddR(P, 24, '01', RidText('01'));
        AddR(P, 25, 'æ', RidText('æ'));
        AddR(P, 26, 'b', RidText('b'));
        AddR(P, 27, 'E', RidText('E'));
        AddR(P, 28, 'ae', RidText('ae'));
        AddR(P, 29, '1', RidText('1'));
        AddR(P, 30, 'a2', RidText('a2'));
        AddR(P, 31, 'ss', RidText('ss'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '$a,(a),01,1,a,-a,A,a b,a.b,a_b,a1,a10,a2,ab,a-b,aB,Ab,ac,ae,æ,b,co op,coop,co-op,e,E,é,É,f,ss,ß,');
        Observer.Verify();
    end;

    [Test]
    procedure RecId_Code_More_Temp()
    var
        P: Record "WB6 Ord" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        P.DeleteAll();
        AddR(P, 1, 'CO OP', RidCode('CO OP'));
        AddR(P, 2, 'AE', RidCode('AE'));
        AddR(P, 3, 'B', RidCode('B'));
        AddR(P, 4, 'CO-OP', RidCode('CO-OP'));
        AddR(P, 5, 'AC', RidCode('AC'));
        AddR(P, 6, 'A', RidCode('A'));
        AddR(P, 7, 'E', RidCode('E'));
        AddR(P, 8, 'G-L', RidCode('G-L'));
        AddR(P, 9, 'F', RidCode('F'));
        AddR(P, 10, 'A-B', RidCode('A-B'));
        AddR(P, 11, 'GL', RidCode('GL'));
        AddR(P, 12, 'A&B', RidCode('A&B'));
        AddR(P, 13, '$A', RidCode('$A'));
        AddR(P, 14, 'COOP', RidCode('COOP'));
        AddR(P, 15, '-A', RidCode('-A'));
        AddR(P, 16, '11', RidCode('11'));
        AddR(P, 17, '%1', RidCode('%1'));
        AddR(P, 18, '01', RidCode('01'));
        AddR(P, 19, '1-1', RidCode('1-1'));
        AddR(P, 20, 'A_B', RidCode('A_B'));
        AddR(P, 21, 'G/L', RidCode('G/L'));
        AddR(P, 22, 'A.B', RidCode('A.B'));
        AddR(P, 23, '(A)', RidCode('(A)'));
        AddR(P, 24, '1 1', RidCode('1 1'));
        AddR(P, 25, '#1', RidCode('#1'));
        AddR(P, 26, 'A B', RidCode('A B'));
        AddR(P, 27, 'A/B', RidCode('A/B'));
        AddR(P, 28, 'AB', RidCode('AB'));
        AddR(P, 29, '1', RidCode('1'));
        P.SetCurrentKey(R);
        Observer.Observe('order', Order(P));
        Observer.Expect('order', '#1,$A,%1,(A),01,1,1 1,11,1-1,A,-A,A B,A&B,A.B,A/B,A_B,AB,A-B,AC,AE,B,CO OP,COOP,CO-OP,E,F,G/L,GL,G-L,');
        Observer.Verify();
    end;

    local procedure Order(var P: Record "WB6 Ord") Result: Text
    begin
        if P.FindSet() then
            repeat
                Result += P.L + ',';
            until P.Next() = 0;
    end;

    local procedure OrderPK(var P: Record "WB6 Ord Guid PK") Result: Text
    begin
        if P.FindSet() then
            repeat
                Result += P.L + ',';
            until P.Next() = 0;
    end;

    local procedure AddG(var P: Record "WB6 Ord"; Id: Integer; L: Text; G: Text)
    begin
        P.Init();
        P.Id := Id;
        P.L := L;
        Evaluate(P.G, G);
        P.Insert();
    end;

    local procedure AddPKG(var P: Record "WB6 Ord Guid PK"; L: Text; G: Text)
    begin
        P.Init();
        Evaluate(P.G, G);
        P.L := L;
        P.Insert();
    end;

    local procedure AddR(var P: Record "WB6 Ord"; Id: Integer; L: Text; R: RecordId)
    begin
        P.Init();
        P.Id := Id;
        P.L := L;
        P.R := R;
        P.Insert();
    end;

    local procedure Blank(): RecordId
    var
        R: RecordId;
    begin
        exit(R);
    end;

    local procedure RidCode(V: Code[20]): RecordId
    var
        T: Record "WB6 Tgt Code";
    begin
        T.C := V;
        exit(T.RecordId());
    end;

    local procedure RidInt(V: Integer): RecordId
    var
        T: Record "WB6 Tgt Int";
    begin
        T.I := V;
        exit(T.RecordId());
    end;

    local procedure RidBig(V: BigInteger): RecordId
    var
        T: Record "WB6 Tgt Big";
    begin
        T.B := V;
        exit(T.RecordId());
    end;

    local procedure RidText(V: Text): RecordId
    var
        T: Record "WB6 Tgt Text";
    begin
        T.T := V;
        exit(T.RecordId());
    end;

    local procedure RidGuid(V: Text): RecordId
    var
        T: Record "WB6 Tgt Guid";
    begin
        Evaluate(T.G, V);
        exit(T.RecordId());
    end;

    local procedure RidLow(V: Integer): RecordId
    var
        T: Record "WB6 Tgt Low";
    begin
        T.I := V;
        exit(T.RecordId());
    end;

    local procedure RidHigh(V: Integer): RecordId
    var
        T: Record "WB6 Tgt High";
    begin
        T.I := V;
        exit(T.RecordId());
    end;

    local procedure RidOpt(V: Integer): RecordId
    var
        T: Record "WB6 Tgt Opt";
    begin
        T.V := V;
        exit(T.RecordId());
    end;

    local procedure RidBool(V: Boolean): RecordId
    var
        T: Record "WB6 Tgt Bool";
    begin
        T.V := V;
        exit(T.RecordId());
    end;

    local procedure RidDate(V: Date): RecordId
    var
        T: Record "WB6 Tgt Date";
    begin
        T.V := V;
        exit(T.RecordId());
    end;

    local procedure RidTime(V: Time): RecordId
    var
        T: Record "WB6 Tgt Time";
    begin
        T.V := V;
        exit(T.RecordId());
    end;

    local procedure RidDT(V: DateTime): RecordId
    var
        T: Record "WB6 Tgt DT";
    begin
        T.V := V;
        exit(T.RecordId());
    end;

    local procedure RidDec(V: Decimal): RecordId
    var
        T: Record "WB6 Tgt Dec";
    begin
        T.V := V;
        exit(T.RecordId());
    end;

    local procedure GuidOf(V: Text) G: Guid
    begin
        Evaluate(G, V);
    end;

    local procedure RidComp(C: Code[20]; I: Integer): RecordId
    var
        T: Record "WB6 Tgt Comp";
    begin
        T.C := C;
        T.I := I;
        exit(T.RecordId());
    end;
}
