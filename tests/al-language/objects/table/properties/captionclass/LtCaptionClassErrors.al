// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables 70486 and 70487 and the other objects of this file; the support app's Assert (codeunit 60021).
// BC versions: 27.0+

table 70486 "LT CapErr Target"
{
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}
table 70487 "LT CapErr Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(10; RL; Code[20]) { Caption = 'RL cap'; CaptionClass = '3,L literal'; TableRelation = "LT CapErr Target".Code; }
        field(11; RP; Code[20]) { Caption = 'RP cap'; CaptionClass = 'P plain class'; TableRelation = "LT CapErr Target".Code; }
        field(12; RS; Code[20]) { Caption = 'RS cap'; CaptionClass = 'LTCE,x'; TableRelation = "LT CapErr Target".Code; }
        field(13; RE; Code[20]) { Caption = 'RE cap'; CaptionClass = '3,'; TableRelation = "LT CapErr Target".Code; }
        field(14; RN; Code[20]) { Caption = 'RN cap'; TableRelation = "LT CapErr Target".Code; }
        field(15; VL; Code[20])
        {
            Caption = 'VL cap'; CaptionClass = '3,L literal';
            trigger OnValidate()
            begin
                if VL = 'FE' then FieldError(VL);
                if VL = 'FM' then FieldError(VL, 'is bad');
                if VL = 'TF' then TestField(VL, 'Z');
                if VL = 'TB' then TestField(BLblank);
            end;
        }
        field(16; BLblank; Code[10]) { Caption = 'BLblank cap'; CaptionClass = '3,L literal'; }
        field(17; FL; Boolean) { Caption = 'FL cap'; CaptionClass = '3,L literal'; }
        field(18; VP; Code[20])
        {
            Caption = 'VP cap'; CaptionClass = 'P plain class';
            trigger OnValidate()
            begin
                if VP = 'FE' then FieldError(VP);
                if VP = 'FM' then FieldError(VP, 'is bad');
                if VP = 'TF' then TestField(VP, 'Z');
                if VP = 'TB' then TestField(BPblank);
            end;
        }
        field(19; BPblank; Code[10]) { Caption = 'BPblank cap'; CaptionClass = 'P plain class'; }
        field(20; FP; Boolean) { Caption = 'FP cap'; CaptionClass = 'P plain class'; }
        field(21; VS; Code[20])
        {
            Caption = 'VS cap'; CaptionClass = 'LTCE,x';
            trigger OnValidate()
            begin
                if VS = 'FE' then FieldError(VS);
                if VS = 'FM' then FieldError(VS, 'is bad');
                if VS = 'TF' then TestField(VS, 'Z');
                if VS = 'TB' then TestField(BSblank);
            end;
        }
        field(22; BSblank; Code[10]) { Caption = 'BSblank cap'; CaptionClass = 'LTCE,x'; }
        field(23; FS; Boolean) { Caption = 'FS cap'; CaptionClass = 'LTCE,x'; }
        field(24; VE; Code[20])
        {
            Caption = 'VE cap'; CaptionClass = '3,';
            trigger OnValidate()
            begin
                if VE = 'FE' then FieldError(VE);
                if VE = 'FM' then FieldError(VE, 'is bad');
                if VE = 'TF' then TestField(VE, 'Z');
                if VE = 'TB' then TestField(BEblank);
            end;
        }
        field(25; BEblank; Code[10]) { Caption = 'BEblank cap'; CaptionClass = '3,'; }
        field(26; FE; Boolean) { Caption = 'FE cap'; CaptionClass = '3,'; }
        field(27; VN; Code[20])
        {
            Caption = 'VN cap';
            trigger OnValidate()
            begin
                if VN = 'FE' then FieldError(VN);
                if VN = 'FM' then FieldError(VN, 'is bad');
                if VN = 'TF' then TestField(VN, 'Z');
                if VN = 'TB' then TestField(BNblank);
            end;
        }
        field(28; BNblank; Code[10]) { Caption = 'BNblank cap'; }
        field(29; FN; Boolean) { Caption = 'FN cap'; }
    }
    keys { key(PK; Code) { Clustered = true; } }
}
codeunit 70489 "LT CapErr Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure Resolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea = 'LTCE' then begin
            Caption := 'S resolved';
            Resolved := true;
        end;
    end;
}
page 70488 "LT CapErr List"
{
    PageType = List;
    SourceTable = "LT CapErr Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(RL; Rec.RL) { ApplicationArea = All; }
                field(VL; Rec.VL) { ApplicationArea = All; }
                field(FL; Rec.FL) { ApplicationArea = All; }
                field(RP; Rec.RP) { ApplicationArea = All; }
                field(VP; Rec.VP) { ApplicationArea = All; }
                field(FP; Rec.FP) { ApplicationArea = All; }
                field(RS; Rec.RS) { ApplicationArea = All; }
                field(VS; Rec.VS) { ApplicationArea = All; }
                field(FS; Rec.FS) { ApplicationArea = All; }
                field(RE; Rec.RE) { ApplicationArea = All; }
                field(VE; Rec.VE) { ApplicationArea = All; }
                field(FE; Rec.FE) { ApplicationArea = All; }
                field(RN; Rec.RN) { ApplicationArea = All; }
                field(VN; Rec.VN) { ApplicationArea = All; }
                field(FN; Rec.FN) { ApplicationArea = All; }
            }
        }
    }
}
// The error texts of a field with a CaptionClass under 1033: relation, FieldError, TestField and a refused Boolean entry.
// RL..FL: CaptionClass '3,<text>'; RP..: a text with no comma; RS..: resolved by a subscriber; RE..: '3,'; RN..: none.
// Business Central names the field by the CaptionClass text, or by the Caption where that text is empty.
codeunit 70490 "LT CapErr Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Error_RL_MISSING()
    begin
        Initialize();
        SetOnPage('RL', 'MISSING');
        Assert.AreEqual('Validation error for Field: RL,  Message = ''The field L literal of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VL_FE()
    begin
        Initialize();
        SetOnPage('VL', 'FE');
        Assert.AreEqual('Validation error for Field: VL,  Message = ''L literal must not be FE in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VL_FM()
    begin
        Initialize();
        SetOnPage('VL', 'FM');
        Assert.AreEqual('Validation error for Field: VL,  Message = ''L literal is bad in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VL_TF()
    begin
        Initialize();
        SetOnPage('VL', 'TF');
        Assert.AreEqual('Validation error for Field: VL,  Message = ''L literal must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VL_TB()
    begin
        Initialize();
        SetOnPage('VL', 'TB');
        Assert.AreEqual('Validation error for Field: VL,  Message = ''L literal must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_FL_maybe()
    begin
        Initialize();
        SetOnPage('FL', 'maybe');
        Assert.AreEqual('Validation error for Field: FL,  Message = ''Your entry of ''maybe'' is not an acceptable value for ''L literal''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_RP_MISSING()
    begin
        Initialize();
        SetOnPage('RP', 'MISSING');
        Assert.AreEqual('Validation error for Field: RP,  Message = ''The field P plain class of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VP_FE()
    begin
        Initialize();
        SetOnPage('VP', 'FE');
        Assert.AreEqual('Validation error for Field: VP,  Message = ''P plain class must not be FE in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VP_FM()
    begin
        Initialize();
        SetOnPage('VP', 'FM');
        Assert.AreEqual('Validation error for Field: VP,  Message = ''P plain class is bad in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VP_TF()
    begin
        Initialize();
        SetOnPage('VP', 'TF');
        Assert.AreEqual('Validation error for Field: VP,  Message = ''P plain class must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VP_TB()
    begin
        Initialize();
        SetOnPage('VP', 'TB');
        Assert.AreEqual('Validation error for Field: VP,  Message = ''P plain class must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_FP_maybe()
    begin
        Initialize();
        SetOnPage('FP', 'maybe');
        Assert.AreEqual('Validation error for Field: FP,  Message = ''Your entry of ''maybe'' is not an acceptable value for ''P plain class''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_RS_MISSING()
    begin
        Initialize();
        SetOnPage('RS', 'MISSING');
        Assert.AreEqual('Validation error for Field: RS,  Message = ''The field S resolved of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VS_FE()
    begin
        Initialize();
        SetOnPage('VS', 'FE');
        Assert.AreEqual('Validation error for Field: VS,  Message = ''S resolved must not be FE in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VS_FM()
    begin
        Initialize();
        SetOnPage('VS', 'FM');
        Assert.AreEqual('Validation error for Field: VS,  Message = ''S resolved is bad in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VS_TF()
    begin
        Initialize();
        SetOnPage('VS', 'TF');
        Assert.AreEqual('Validation error for Field: VS,  Message = ''S resolved must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VS_TB()
    begin
        Initialize();
        SetOnPage('VS', 'TB');
        Assert.AreEqual('Validation error for Field: VS,  Message = ''S resolved must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_FS_maybe()
    begin
        Initialize();
        SetOnPage('FS', 'maybe');
        Assert.AreEqual('Validation error for Field: FS,  Message = ''Your entry of ''maybe'' is not an acceptable value for ''S resolved''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_RE_MISSING()
    begin
        Initialize();
        SetOnPage('RE', 'MISSING');
        Assert.AreEqual('Validation error for Field: RE,  Message = ''The field RE cap of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VE_FE()
    begin
        Initialize();
        SetOnPage('VE', 'FE');
        Assert.AreEqual('Validation error for Field: VE,  Message = ''VE cap must not be FE in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VE_FM()
    begin
        Initialize();
        SetOnPage('VE', 'FM');
        Assert.AreEqual('Validation error for Field: VE,  Message = ''VE cap is bad in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VE_TF()
    begin
        Initialize();
        SetOnPage('VE', 'TF');
        Assert.AreEqual('Validation error for Field: VE,  Message = ''VE cap must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VE_TB()
    begin
        Initialize();
        SetOnPage('VE', 'TB');
        Assert.AreEqual('Validation error for Field: VE,  Message = ''BEblank cap must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_FE_maybe()
    begin
        Initialize();
        SetOnPage('FE', 'maybe');
        Assert.AreEqual('Validation error for Field: FE,  Message = ''Your entry of ''maybe'' is not an acceptable Boolean value.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_RN_MISSING()
    begin
        Initialize();
        SetOnPage('RN', 'MISSING');
        Assert.AreEqual('Validation error for Field: RN,  Message = ''The field RN cap of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VN_FE()
    begin
        Initialize();
        SetOnPage('VN', 'FE');
        Assert.AreEqual('Validation error for Field: VN,  Message = ''VN cap must not be FE in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VN_FM()
    begin
        Initialize();
        SetOnPage('VN', 'FM');
        Assert.AreEqual('Validation error for Field: VN,  Message = ''VN cap is bad in LT CapErr Row Code=''A''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VN_TF()
    begin
        Initialize();
        SetOnPage('VN', 'TF');
        Assert.AreEqual('Validation error for Field: VN,  Message = ''VN cap must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_VN_TB()
    begin
        Initialize();
        SetOnPage('VN', 'TB');
        Assert.AreEqual('Validation error for Field: VN,  Message = ''BNblank cap must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_FN_maybe()
    begin
        Initialize();
        SetOnPage('FN', 'maybe');
        Assert.AreEqual('Validation error for Field: FN,  Message = ''Your entry of ''maybe'' is not an acceptable value for ''FN cap''.''', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_RL()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(RL, 'MISSING');
        Assert.AreEqual('The field L literal of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_RP()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(RP, 'MISSING');
        Assert.AreEqual('The field P plain class of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_RS()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(RS, 'MISSING');
        Assert.AreEqual('The field S resolved of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_RE()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(RE, 'MISSING');
        Assert.AreEqual('The field RE cap of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_RN()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(RN, 'MISSING');
        Assert.AreEqual('The field RN cap of table LT CapErr Row contains a value (MISSING) that cannot be found in the related table (LT CapErr Target).', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VL_FE()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VL, 'FE');
        Assert.AreEqual('L literal must not be FE in LT CapErr Row Code=''A''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VL_TF()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VL, 'TF');
        Assert.AreEqual('L literal must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VL_TB()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VL, 'TB');
        Assert.AreEqual('L literal must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VP_FE()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VP, 'FE');
        Assert.AreEqual('P plain class must not be FE in LT CapErr Row Code=''A''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VP_TF()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VP, 'TF');
        Assert.AreEqual('P plain class must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VP_TB()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VP, 'TB');
        Assert.AreEqual('P plain class must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VS_FE()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VS, 'FE');
        Assert.AreEqual('S resolved must not be FE in LT CapErr Row Code=''A''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VS_TF()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VS, 'TF');
        Assert.AreEqual('S resolved must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VS_TB()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VS, 'TB');
        Assert.AreEqual('S resolved must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VE_FE()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VE, 'FE');
        Assert.AreEqual('VE cap must not be FE in LT CapErr Row Code=''A''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VE_TF()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VE, 'TF');
        Assert.AreEqual('VE cap must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VE_TB()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VE, 'TB');
        Assert.AreEqual('BEblank cap must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VN_FE()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VN, 'FE');
        Assert.AreEqual('VN cap must not be FE in LT CapErr Row Code=''A''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VN_TF()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VN, 'TF');
        Assert.AreEqual('VN cap must be equal to ''Z''  in LT CapErr Row: Code=A. Current value is ''TF''.', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure Error_REC_VN_TB()
    var
        R: Record "LT CapErr Row";
    begin
        Initialize();
        R.Get('A');
        asserterror R.Validate(VN, 'TB');
        Assert.AreEqual('BNblank cap must have a value in LT CapErr Row: Code=A. It cannot be zero or empty.', GetLastErrorText(), 'error text');
    end;

    local procedure Initialize()
    var
        R: Record "LT CapErr Row";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
        R.Code := 'A';
        R.Insert();
        Commit();
    end;

    local procedure SetOnPage(Name: Text; V: Text)
    var
        P: TestPage "LT CapErr List";
    begin
        P.OpenEdit();
        asserterror
        case Name of
            'RL': P.RL.SetValue(V);
            'VL': P.VL.SetValue(V);
            'FL': P.FL.SetValue(V);
            'RP': P.RP.SetValue(V);
            'VP': P.VP.SetValue(V);
            'FP': P.FP.SetValue(V);
            'RS': P.RS.SetValue(V);
            'VS': P.VS.SetValue(V);
            'FS': P.FS.SetValue(V);
            'RE': P.RE.SetValue(V);
            'VE': P.VE.SetValue(V);
            'FE': P.FE.SetValue(V);
            'RN': P.RN.SetValue(V);
            'VN': P.VN.SetValue(V);
            'FN': P.FN.SetValue(V);
        end;
    end;
}
