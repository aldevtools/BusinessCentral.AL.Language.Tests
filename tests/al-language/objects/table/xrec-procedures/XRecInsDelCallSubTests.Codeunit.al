// al-runner issue 6924: the xRec that a procedure or a Validate reads when a subscriber of a table event calls it, and the
// subscriber declares only Rec (and CurrFieldNo or RunTrigger). Serial is 1 stored and 7 in the variable at the statement;
// the subscriber adds 1000 before the call. 7 is the operation's xRec, 1007 is an xRec of the nested Validate itself.
// Values measured on BC 28.5 only.
codeunit 89576 "LT XIDS Mode"
{
    SingleInstance = true;
    var Ev: Text; Reader: Text; Log: Text;
    procedure Start(E: Text; R: Text) begin Ev := E; Reader := R; Log := ''; end;
    procedure At(E: Text): Boolean begin exit(Ev = E); end;
    procedure How(): Text begin exit(Reader); end;
    procedure Note(V: Integer) begin Log += Format(V) + ';'; end;
    procedure Take(): Text begin exit(Log); end;
}
table 89575 "LT XIDS Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Mirror; Integer) { trigger OnValidate() var Mode: Codeunit "LT XIDS Mode"; begin Mode.Note(xRec.Serial); end; }
        field(4; Other; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    procedure Proc() var Mode: Codeunit "LT XIDS Mode"; begin Mode.Note(xRec.Serial); end;
}
codeunit 89577 "LT XIDS Via"
{
    procedure Proc(var R: Record "LT XIDS Row") begin R.Proc(); end;
}
codeunit 89578 "LT XIDS Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnBeforeValidateEvent', 'Other', false, false)]
    local procedure SBV(var Rec: Record "LT XIDS Row"; CurrFieldNo: Integer)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('BV') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnAfterValidateEvent', 'Other', false, false)]
    local procedure SAV(var Rec: Record "LT XIDS Row"; CurrFieldNo: Integer)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('AV') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SBI(var Rec: Record "LT XIDS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('BI') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure SAI(var Rec: Record "LT XIDS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('AI') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure SBM(var Rec: Record "LT XIDS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('BM') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure SAM(var Rec: Record "LT XIDS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('AM') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SBD(var Rec: Record "LT XIDS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('BD') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"LT XIDS Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure SAD(var Rec: Record "LT XIDS Row"; RunTrigger: Boolean)
    var Mode: Codeunit "LT XIDS Mode"; Via: Codeunit "LT XIDS Via";
    begin
        if not Mode.At('AD') then exit;
        Mode.Start('', Mode.How());
        Rec.Serial += 1000;
        case Mode.How() of
            'V': Rec.Validate(Mirror, 5);
            'P': Rec.Proc();
            'CP': Via.Proc(Rec);
        end;
    end;
}
codeunit 89579 "LT XIDS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Prepare(var R: Record "LT XIDS Row"; Stored: Boolean)
    var Mode: Codeunit "LT XIDS Mode";
    begin
        Mode.Start('', '');
        R.DeleteAll();
        R.Id := 1;
        R.Serial := 1;
        if Stored then R.Insert();
        R.Serial := 7;
    end;

    [Test]
    procedure BV_V()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BV', 'V');
        R.Validate(Other, 5);
        Check('1007;');
    end;

    [Test]
    procedure BV_P()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BV', 'P');
        R.Validate(Other, 5);
        Check('7;');
    end;

    [Test]
    procedure BV_CP()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BV', 'CP');
        R.Validate(Other, 5);
        Check('7;');
    end;

    [Test]
    procedure AV_V()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AV', 'V');
        R.Validate(Other, 5);
        Check('1007;');
    end;

    [Test]
    procedure AV_P()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AV', 'P');
        R.Validate(Other, 5);
        Check('7;');
    end;

    [Test]
    procedure AV_CP()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AV', 'CP');
        R.Validate(Other, 5);
        Check('7;');
    end;

    [Test]
    procedure BI_V_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('BI', 'V');
        R.Insert(true);
        Check('1007;');
    end;

    [Test]
    procedure BI_V_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('BI', 'V');
        R.Insert(false);
        Check('1007;');
    end;

    [Test]
    procedure BI_P_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('BI', 'P');
        R.Insert(true);
        Check('7;');
    end;

    [Test]
    procedure BI_P_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('BI', 'P');
        R.Insert(false);
        Check('7;');
    end;

    [Test]
    procedure BI_CP_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('BI', 'CP');
        R.Insert(true);
        Check('7;');
    end;

    [Test]
    procedure BI_CP_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('BI', 'CP');
        R.Insert(false);
        Check('7;');
    end;

    [Test]
    procedure AI_V_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('AI', 'V');
        R.Insert(true);
        Check('1007;');
    end;

    [Test]
    procedure AI_V_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('AI', 'V');
        R.Insert(false);
        Check('1007;');
    end;

    [Test]
    procedure AI_P_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('AI', 'P');
        R.Insert(true);
        Check('7;');
    end;

    [Test]
    procedure AI_P_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('AI', 'P');
        R.Insert(false);
        Check('7;');
    end;

    [Test]
    procedure AI_CP_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('AI', 'CP');
        R.Insert(true);
        Check('7;');
    end;

    [Test]
    procedure AI_CP_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, false);
        Mode.Start('AI', 'CP');
        R.Insert(false);
        Check('7;');
    end;

    [Test]
    procedure BM_V_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BM', 'V');
        R.Modify(true);
        Check('1007;');
    end;

    [Test]
    procedure BM_V_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BM', 'V');
        R.Modify(false);
        Check('1007;');
    end;

    [Test]
    procedure BM_P_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BM', 'P');
        R.Modify(true);
        Check('7;');
    end;

    [Test]
    procedure BM_P_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BM', 'P');
        R.Modify(false);
        Check('7;');
    end;

    [Test]
    procedure BM_CP_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BM', 'CP');
        R.Modify(true);
        Check('7;');
    end;

    [Test]
    procedure BM_CP_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BM', 'CP');
        R.Modify(false);
        Check('7;');
    end;

    [Test]
    procedure AM_V_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AM', 'V');
        R.Modify(true);
        Check('1007;');
    end;

    [Test]
    procedure AM_V_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AM', 'V');
        R.Modify(false);
        Check('1007;');
    end;

    [Test]
    procedure AM_P_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AM', 'P');
        R.Modify(true);
        Check('7;');
    end;

    [Test]
    procedure AM_P_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AM', 'P');
        R.Modify(false);
        Check('7;');
    end;

    [Test]
    procedure AM_CP_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AM', 'CP');
        R.Modify(true);
        Check('7;');
    end;

    [Test]
    procedure AM_CP_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AM', 'CP');
        R.Modify(false);
        Check('7;');
    end;

    [Test]
    procedure BD_V_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BD', 'V');
        R.Delete(true);
        Check('1007;');
    end;

    [Test]
    procedure BD_V_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BD', 'V');
        R.Delete(false);
        Check('1007;');
    end;

    [Test]
    procedure BD_P_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BD', 'P');
        R.Delete(true);
        Check('7;');
    end;

    [Test]
    procedure BD_P_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BD', 'P');
        R.Delete(false);
        Check('7;');
    end;

    [Test]
    procedure BD_CP_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BD', 'CP');
        R.Delete(true);
        Check('7;');
    end;

    [Test]
    procedure BD_CP_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('BD', 'CP');
        R.Delete(false);
        Check('7;');
    end;

    [Test]
    procedure AD_V_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AD', 'V');
        R.Delete(true);
        Check('1007;');
    end;

    [Test]
    procedure AD_V_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AD', 'V');
        R.Delete(false);
        Check('1007;');
    end;

    [Test]
    procedure AD_P_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AD', 'P');
        R.Delete(true);
        Check('7;');
    end;

    [Test]
    procedure AD_P_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AD', 'P');
        R.Delete(false);
        Check('7;');
    end;

    [Test]
    procedure AD_CP_T()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AD', 'CP');
        R.Delete(true);
        Check('7;');
    end;

    [Test]
    procedure AD_CP_F()
    var R: Record "LT XIDS Row"; Mode: Codeunit "LT XIDS Mode";
    begin
        Prepare(R, true);
        Mode.Start('AD', 'CP');
        R.Delete(false);
        Check('7;');
    end;

    local procedure Check(Expected: Text)
    var Mode: Codeunit "LT XIDS Mode"; Got: Text;
    begin
        Got := Mode.Take();
        if Got <> Expected then Error('GOT %1', Got);
    end;
}
