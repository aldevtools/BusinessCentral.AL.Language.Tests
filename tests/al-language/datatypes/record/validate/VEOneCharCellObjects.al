// Objects of VEOneCharOtherAppTests.al (codeunit 68892): one-character and two-character twin fields of every field type, FlowFields
// and FlowFilters, and the two fields a page filter, a part link and an XmlPort import fill.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// BC versions: 27-29

// local object: one log codeunit for the subscribers of these objects, used by codeunit 68892 only.
codeunit 71320 "VE OC Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(Value: Text)
    begin
        Text += Value + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Text;
        Text := '';
    end;
}

// local object: the enum type of a one-character field.
enum 71320 "VE OC Enum"
{
    value(0; One) { }
    value(1; Two) { }
}

// local object: the field names and types are what is under test.
table 71320 "VE OC Types"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; B; Boolean) { }
        field(3; BB; Boolean) { }
        field(4; D; Decimal) { }
        field(5; DD; Decimal) { }
        field(6; I; BigInteger) { }
        field(7; II; BigInteger) { }
        field(8; X; Text[20]) { }
        field(9; XX; Text[20]) { }
        field(10; A; Date) { }
        field(11; AA; Date) { }
        field(12; M; Time) { }
        field(13; MM; Time) { }
        field(14; W; DateTime) { }
        field(15; WW; DateTime) { }
        field(16; O; Option) { OptionMembers = a,b; }
        field(17; OO; Option) { OptionMembers = a,b; }
        field(18; E; Enum "VE OC Enum") { }
        field(19; EE; Enum "VE OC Enum") { }
        field(20; G; Guid) { }
        field(21; GG; Guid) { }
        field(22; R; RecordId) { }
        field(23; RR; RecordId) { }
        field(24; U; Duration) { }
        field(25; UU; Duration) { }
        field(26; F; DateFormula) { }
        field(27; FF; DateFormula) { }
        field(28; "7"; Integer) { }
        field(29; "77"; Integer) { }
        field(30; "%"; Integer) { }
        field(31; "%%"; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: one subscriber per validate event of the fields of "VE OC Types".
codeunit 71321 "VE OC Type Subscribers"
{
    var
        Log: Codeunit "VE OC Log";

    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'B', false, false)]
    local procedure b01() begin Log.Add('<B'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'B', false, false)]
    local procedure a01() begin Log.Add('>B'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'BB', false, false)]
    local procedure b02() begin Log.Add('<BB'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'BB', false, false)]
    local procedure a02() begin Log.Add('>BB'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'D', false, false)]
    local procedure b03() begin Log.Add('<D'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'D', false, false)]
    local procedure a03() begin Log.Add('>D'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'DD', false, false)]
    local procedure b04() begin Log.Add('<DD'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'DD', false, false)]
    local procedure a04() begin Log.Add('>DD'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'I', false, false)]
    local procedure b05() begin Log.Add('<I'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'I', false, false)]
    local procedure a05() begin Log.Add('>I'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'II', false, false)]
    local procedure b06() begin Log.Add('<II'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'II', false, false)]
    local procedure a06() begin Log.Add('>II'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'X', false, false)]
    local procedure b07() begin Log.Add('<X'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'X', false, false)]
    local procedure a07() begin Log.Add('>X'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'XX', false, false)]
    local procedure b08() begin Log.Add('<XX'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'XX', false, false)]
    local procedure a08() begin Log.Add('>XX'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'A', false, false)]
    local procedure b09() begin Log.Add('<A'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'A', false, false)]
    local procedure a09() begin Log.Add('>A'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'AA', false, false)]
    local procedure b10() begin Log.Add('<AA'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'AA', false, false)]
    local procedure a10() begin Log.Add('>AA'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'M', false, false)]
    local procedure b11() begin Log.Add('<M'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'M', false, false)]
    local procedure a11() begin Log.Add('>M'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'MM', false, false)]
    local procedure b12() begin Log.Add('<MM'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'MM', false, false)]
    local procedure a12() begin Log.Add('>MM'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'W', false, false)]
    local procedure b13() begin Log.Add('<W'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'W', false, false)]
    local procedure a13() begin Log.Add('>W'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'WW', false, false)]
    local procedure b14() begin Log.Add('<WW'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'WW', false, false)]
    local procedure a14() begin Log.Add('>WW'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'O', false, false)]
    local procedure b15() begin Log.Add('<O'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'O', false, false)]
    local procedure a15() begin Log.Add('>O'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'OO', false, false)]
    local procedure b16() begin Log.Add('<OO'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'OO', false, false)]
    local procedure a16() begin Log.Add('>OO'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'E', false, false)]
    local procedure b17() begin Log.Add('<E'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'E', false, false)]
    local procedure a17() begin Log.Add('>E'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'EE', false, false)]
    local procedure b18() begin Log.Add('<EE'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'EE', false, false)]
    local procedure a18() begin Log.Add('>EE'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'G', false, false)]
    local procedure b19() begin Log.Add('<G'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'G', false, false)]
    local procedure a19() begin Log.Add('>G'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'GG', false, false)]
    local procedure b20() begin Log.Add('<GG'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'GG', false, false)]
    local procedure a20() begin Log.Add('>GG'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'R', false, false)]
    local procedure b21() begin Log.Add('<R'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'R', false, false)]
    local procedure a21() begin Log.Add('>R'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'RR', false, false)]
    local procedure b22() begin Log.Add('<RR'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'RR', false, false)]
    local procedure a22() begin Log.Add('>RR'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'U', false, false)]
    local procedure b23() begin Log.Add('<U'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'U', false, false)]
    local procedure a23() begin Log.Add('>U'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'UU', false, false)]
    local procedure b24() begin Log.Add('<UU'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'UU', false, false)]
    local procedure a24() begin Log.Add('>UU'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'F', false, false)]
    local procedure b25() begin Log.Add('<F'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'F', false, false)]
    local procedure a25() begin Log.Add('>F'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', 'FF', false, false)]
    local procedure b26() begin Log.Add('<FF'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', 'FF', false, false)]
    local procedure a26() begin Log.Add('>FF'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', '7', false, false)]
    local procedure b27() begin Log.Add('<7'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', '7', false, false)]
    local procedure a27() begin Log.Add('>7'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', '77', false, false)]
    local procedure b28() begin Log.Add('<77'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', '77', false, false)]
    local procedure a28() begin Log.Add('>77'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', '%', false, false)]
    local procedure b29() begin Log.Add('<%'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', '%', false, false)]
    local procedure a29() begin Log.Add('>%'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnBeforeValidateEvent', '%%', false, false)]
    local procedure b30() begin Log.Add('<%%'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Types", 'OnAfterValidateEvent', '%%', false, false)]
    local procedure a30() begin Log.Add('>%%'); end;
}

// local object: the source rows of the FlowFields.
table 71321 "VE OC Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry"; Integer) { }
        field(2; K; Code[10]) { }
        field(3; Amt; Decimal) { }
        field(4; Qty; Integer) { }
        field(5; Day; Date) { }
    }

    keys
    {
        key(PK; "Entry") { Clustered = true; }
    }
}

// local object: the field classes and their names are what is under test.
table 71322 "VE OC Flow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; S; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("VE OC Src".Amt where(K = field(K)));
        }
        field(3; SS; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("VE OC Src".Amt where(K = field(K)));
        }
        field(4; C; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("VE OC Src" where(K = field(K)));
        }
        field(5; CC; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("VE OC Src" where(K = field(K)));
        }
        field(6; L; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("VE OC Src".Amt where(K = field(K)));
        }
        field(7; LL; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("VE OC Src".Amt where(K = field(K)));
        }
        field(8; J; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("VE OC Src".Qty where(K = field(K)));
        }
        field(9; JJ; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("VE OC Src".Qty where(K = field(K)));
        }
        field(10; V; Date) { FieldClass = FlowFilter; }
        field(11; VV; Date) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: one subscriber per validate event of the fields of "VE OC Flow".
codeunit 71322 "VE OC Flow Subscribers"
{
    var
        Log: Codeunit "VE OC Log";

    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'S', false, false)]
    local procedure b01() begin Log.Add('<S'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'S', false, false)]
    local procedure a01() begin Log.Add('>S'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'SS', false, false)]
    local procedure b02() begin Log.Add('<SS'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'SS', false, false)]
    local procedure a02() begin Log.Add('>SS'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'C', false, false)]
    local procedure b03() begin Log.Add('<C'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'C', false, false)]
    local procedure a03() begin Log.Add('>C'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'CC', false, false)]
    local procedure b04() begin Log.Add('<CC'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'CC', false, false)]
    local procedure a04() begin Log.Add('>CC'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'L', false, false)]
    local procedure b05() begin Log.Add('<L'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'L', false, false)]
    local procedure a05() begin Log.Add('>L'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'LL', false, false)]
    local procedure b06() begin Log.Add('<LL'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'LL', false, false)]
    local procedure a06() begin Log.Add('>LL'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'J', false, false)]
    local procedure b07() begin Log.Add('<J'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'J', false, false)]
    local procedure a07() begin Log.Add('>J'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'JJ', false, false)]
    local procedure b08() begin Log.Add('<JJ'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'JJ', false, false)]
    local procedure a08() begin Log.Add('>JJ'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'V', false, false)]
    local procedure b09() begin Log.Add('<V'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'V', false, false)]
    local procedure a09() begin Log.Add('>V'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnBeforeValidateEvent', 'VV', false, false)]
    local procedure b10() begin Log.Add('<VV'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Flow", 'OnAfterValidateEvent', 'VV', false, false)]
    local procedure a10() begin Log.Add('>VV'); end;
}

// local object: the header of the part link.
table 71323 "VE OC Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Code[10]) { }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

// local object: the line whose one-character and two-character key fields the platform fills.
table 71324 "VE OC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; P; Code[10]) { }
        field(2; PP; Code[10]) { }
        field(3; "Entry"; Integer) { }
        field(4; Q; Integer) { }
        field(5; QQ; Integer) { }
        field(6; Note; Text[20]) { }
    }

    keys
    {
        key(PK; P, PP, "Entry") { Clustered = true; }
    }
}

// local object: one subscriber per validate event of the fields of "VE OC Line".
codeunit 71323 "VE OC Line Subscribers"
{
    var
        Log: Codeunit "VE OC Log";

    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnBeforeValidateEvent', 'P', false, false)]
    local procedure b01() begin Log.Add('<P'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnAfterValidateEvent', 'P', false, false)]
    local procedure a01() begin Log.Add('>P'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnBeforeValidateEvent', 'PP', false, false)]
    local procedure b02() begin Log.Add('<PP'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnAfterValidateEvent', 'PP', false, false)]
    local procedure a02() begin Log.Add('>PP'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnBeforeValidateEvent', 'Q', false, false)]
    local procedure b03() begin Log.Add('<Q'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnAfterValidateEvent', 'Q', false, false)]
    local procedure a03() begin Log.Add('>Q'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnBeforeValidateEvent', 'QQ', false, false)]
    local procedure b04() begin Log.Add('<QQ'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Line", 'OnAfterValidateEvent', 'QQ', false, false)]
    local procedure a04() begin Log.Add('>QQ'); end;
}

// local object: the card of a new line under a page filter.
page 71320 "VE OC Line Card"
{
    PageType = Card;
    SourceTable = "VE OC Line";

    layout
    {
        area(Content)
        {
            field(P; Rec.P) { ApplicationArea = All; }
            field(PP; Rec.PP) { ApplicationArea = All; }
            field(EntryNo; Rec."Entry") { ApplicationArea = All; }
            field(Q; Rec.Q) { ApplicationArea = All; }
            field(QQ; Rec.QQ) { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }
}

// local object: the linked part.
page 71321 "VE OC Part"
{
    PageType = ListPart;
    SourceTable = "VE OC Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(P; Rec.P) { ApplicationArea = All; }
                field(PP; Rec.PP) { ApplicationArea = All; }
                field(EntryNo; Rec."Entry") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

// local object: the page that links the part to both key fields.
page 71322 "VE OC Head Card"
{
    PageType = Card;
    SourceTable = "VE OC Head";

    layout
    {
        area(Content)
        {
            field(No; Rec.No) { ApplicationArea = All; }
            part(Lines; "VE OC Part")
            {
                ApplicationArea = All;
                SubPageLink = P = field(No), PP = field(No);
            }
        }
    }
}

// local object: the related table of the imported fields.
table 71325 "VE OC Rel"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: the imported fields have a TableRelation.
table 71326 "VE OC Imp"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; H; Code[20]) { TableRelation = "VE OC Rel"; }
        field(3; HH; Code[20]) { TableRelation = "VE OC Rel"; }
        field(4; Data; Blob) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: one subscriber per validate event of the fields of "VE OC Imp".
codeunit 71324 "VE OC Imp Subscribers"
{
    var
        Log: Codeunit "VE OC Log";

    [EventSubscriber(ObjectType::Table, Database::"VE OC Imp", 'OnBeforeValidateEvent', 'H', false, false)]
    local procedure b01() begin Log.Add('<H'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Imp", 'OnAfterValidateEvent', 'H', false, false)]
    local procedure a01() begin Log.Add('>H'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Imp", 'OnBeforeValidateEvent', 'HH', false, false)]
    local procedure b02() begin Log.Add('<HH'); end;
    [EventSubscriber(ObjectType::Table, Database::"VE OC Imp", 'OnAfterValidateEvent', 'HH', false, false)]
    local procedure a02() begin Log.Add('>HH'); end;
}

// local object: an XmlPort import with OnAfterAssignField on both fields.
xmlport 71320 "VE OC Imp Port"
{
    Direction = Import;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Imp; "VE OC Imp")
            {
                fieldelement(K; Imp.K) { }
                fieldelement(H; Imp.H)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('AAF H');
                    end;
                }
                fieldelement(HH; Imp.HH)
                {
                    trigger OnAfterAssignField()
                    begin
                        Log.Add('AAF HH');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "VE OC Log";
}
