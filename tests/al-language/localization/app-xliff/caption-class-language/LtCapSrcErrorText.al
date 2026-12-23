// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables 97702 and 97703; translation units in the de-DE file
// The field name in the error of TestField (blank, mismatch), FieldError and a failed table relation check
// Read under 1033 and 1031, where the platform text is German. Each assert names its cell: Err_<field>_<language>.
// TF = TestField(), TM = TestField(value), FE = FieldError, RL = Validate with a value that is not in the related table.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97705 "LT CapSrc Error Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Out: Text;

    [Test]
    procedure Field_ErrorText_OwnCaption_Lang1033()
    begin
        Err(10, 1033);
        Check('OBS|TF=CPlain cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CPlain cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CPlain cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CPlain cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CPlain_1033');
        Err(11, 1033);
        Check('OBS|TF=CL3 three must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CL3 three must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CL3 three is bad in CapSrc Row CapSrc No=''A''.|RL=The field CL3 three of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CL3_1033');
        Err(12, 1033);
        Check('OBS|TF=CL3e cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CL3e cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CL3e cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CL3e cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CL3e_1033');
        Err(13, 1033);
        Check('OBS|TF=CLEmpty cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CLEmpty cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CLEmpty cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CLEmpty cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CLEmpty_1033');
        Err(14, 1033);
        Check('OBS|TF=CL2 two Excl. VAT must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CL2 two Excl. VAT must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CL2 two Excl. VAT is bad in CapSrc Row CapSrc No=''A''.|RL=The field CL2 two Excl. VAT of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CL2_1033');
        Err(15, 1033);
        Check('OBS|TF=answer CLSub 1033 must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=answer CLSub 1033 must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=answer CLSub 1033 is bad in CapSrc Row CapSrc No=''A''.|RL=The field answer CLSub 1033 of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CLSub_1033');
        Err(16, 1033);
        Check('OBS|TF=CLSubE cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CLSubE cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CLSubE cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CLSubE cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CLSubE_1033');
        Err(17, 1033);
        Check('OBS|TF=LTCSQ,CLNone must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=LTCSQ,CLNone must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=LTCSQ,CLNone is bad in CapSrc Row CapSrc No=''A''.|RL=The field LTCSQ,CLNone of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CLNone_1033');
        Err(18, 1033);
        Check('OBS|TF=CLText nocomma must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CLText nocomma must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CLText nocomma is bad in CapSrc Row CapSrc No=''A''.|RL=The field CLText nocomma of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CLText_1033');
        Err(19, 1033);
        Check('OBS|TF=CX3 three must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CX3 three must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CX3 three is bad in CapSrc Row CapSrc No=''A''.|RL=The field CX3 three of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CX3_1033');
        Err(20, 1033);
        Check('OBS|TF=CX3e cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CX3e cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CX3e cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CX3e cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CX3e_1033');
        Err(21, 1033);
        Check('OBS|TF=CXEmpty cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CXEmpty cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CXEmpty cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CXEmpty cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CXEmpty_1033');
        Err(22, 1033);
        Check('OBS|TF=CX2 two Excl. VAT must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CX2 two Excl. VAT must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CX2 two Excl. VAT is bad in CapSrc Row CapSrc No=''A''.|RL=The field CX2 two Excl. VAT of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CX2_1033');
        Err(23, 1033);
        Check('OBS|TF=answer CXSub 1033 must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=answer CXSub 1033 must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=answer CXSub 1033 is bad in CapSrc Row CapSrc No=''A''.|RL=The field answer CXSub 1033 of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CXSub_1033');
        Err(24, 1033);
        Check('OBS|TF=CXSubE cap must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CXSubE cap must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CXSubE cap is bad in CapSrc Row CapSrc No=''A''.|RL=The field CXSubE cap of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CXSubE_1033');
        Err(25, 1033);
        Check('OBS|TF=LTCSQ,CXNone must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=LTCSQ,CXNone must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=LTCSQ,CXNone is bad in CapSrc Row CapSrc No=''A''.|RL=The field LTCSQ,CXNone of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CXNone_1033');
        Err(26, 1033);
        Check('OBS|TF=CXText nocomma must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=CXText nocomma must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=CXText nocomma is bad in CapSrc Row CapSrc No=''A''.|RL=The field CXText nocomma of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_CXText_1033');
    end;

    [Test]
    procedure Field_ErrorText_OwnCaption_Lang1031()
    begin
        Err(10, 1031);
        Check('OBS|TF=''CPlain cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CPlain cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CPlain cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CPlain cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CPlain_1031');
        Err(11, 1031);
        Check('OBS|TF=''CL3 three'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CL3 three'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CL3 three is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CL3 three'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CL3_1031');
        Err(12, 1031);
        Check('OBS|TF=''CL3e cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CL3e cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CL3e cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CL3e cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CL3e_1031');
        Err(13, 1031);
        Check('OBS|TF=''CLEmpty cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CLEmpty cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CLEmpty cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CLEmpty cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CLEmpty_1031');
        Err(14, 1031);
        Check('OBS|TF=''CL2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CL2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CL2 two Excl. VAT is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CL2 two Excl. VAT'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CL2_1031');
        Err(15, 1031);
        Check('OBS|TF=''answer CLSub 1031'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''answer CLSub 1031'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=answer CLSub 1031 is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''answer CLSub 1031'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CLSub_1031');
        Err(16, 1031);
        Check('OBS|TF=''CLSubE cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CLSubE cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CLSubE cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CLSubE cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CLSubE_1031');
        Err(17, 1031);
        Check('OBS|TF=''LTCSQ,CLNone'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''LTCSQ,CLNone'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=LTCSQ,CLNone is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''LTCSQ,CLNone'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CLNone_1031');
        Err(18, 1031);
        Check('OBS|TF=''CLText nocomma'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CLText nocomma'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CLText nocomma is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CLText nocomma'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CLText_1031');
        Err(19, 1031);
        Check('OBS|TF=''CX3 three'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CX3 three'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CX3 three is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CX3 three'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CX3_1031');
        Err(20, 1031);
        Check('OBS|TF=''CX3e cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CX3e cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CX3e cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CX3e cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CX3e_1031');
        Err(21, 1031);
        Check('OBS|TF=''CXEmpty cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CXEmpty cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CXEmpty cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CXEmpty cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CXEmpty_1031');
        Err(22, 1031);
        Check('OBS|TF=''CX2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CX2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CX2 two Excl. VAT is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CX2 two Excl. VAT'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CX2_1031');
        Err(23, 1031);
        Check('OBS|TF=''answer CXSub 1031'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''answer CXSub 1031'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=answer CXSub 1031 is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''answer CXSub 1031'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CXSub_1031');
        Err(24, 1031);
        Check('OBS|TF=''CXSubE cap [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CXSubE cap [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CXSubE cap [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CXSubE cap [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CXSubE_1031');
        Err(25, 1031);
        Check('OBS|TF=''LTCSQ,CXNone'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''LTCSQ,CXNone'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=LTCSQ,CXNone is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''LTCSQ,CXNone'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CXNone_1031');
        Err(26, 1031);
        Check('OBS|TF=''CXText nocomma'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''CXText nocomma'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=CXText nocomma is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''CXText nocomma'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_CXText_1031');
    end;

    [Test]
    procedure Field_ErrorText_CaptionML_Lang1033()
    begin
        Err(27, 1033);
        Check('OBS|TF=MPlain enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MPlain enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MPlain enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field MPlain enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MPlain_1033');
        Err(28, 1033);
        Check('OBS|TF=ML3 three must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=ML3 three must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=ML3 three is bad in CapSrc Row CapSrc No=''A''.|RL=The field ML3 three of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_ML3_1033');
        Err(29, 1033);
        Check('OBS|TF=ML3e enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=ML3e enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=ML3e enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field ML3e enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_ML3e_1033');
        Err(30, 1033);
        Check('OBS|TF=MLEmpty enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MLEmpty enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MLEmpty enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field MLEmpty enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MLEmpty_1033');
        Err(31, 1033);
        Check('OBS|TF=ML2 two Excl. VAT must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=ML2 two Excl. VAT must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=ML2 two Excl. VAT is bad in CapSrc Row CapSrc No=''A''.|RL=The field ML2 two Excl. VAT of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_ML2_1033');
        Err(32, 1033);
        Check('OBS|TF=answer MLSub 1033 must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=answer MLSub 1033 must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=answer MLSub 1033 is bad in CapSrc Row CapSrc No=''A''.|RL=The field answer MLSub 1033 of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MLSub_1033');
        Err(33, 1033);
        Check('OBS|TF=MLSubE enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MLSubE enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MLSubE enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field MLSubE enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MLSubE_1033');
        Err(34, 1033);
        Check('OBS|TF=LTCSQ,MLNone must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=LTCSQ,MLNone must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=LTCSQ,MLNone is bad in CapSrc Row CapSrc No=''A''.|RL=The field LTCSQ,MLNone of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MLNone_1033');
        Err(35, 1033);
        Check('OBS|TF=MLText nocomma must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MLText nocomma must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MLText nocomma is bad in CapSrc Row CapSrc No=''A''.|RL=The field MLText nocomma of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MLText_1033');
        Err(36, 1033);
        Check('OBS|TF=MX3 three must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MX3 three must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MX3 three is bad in CapSrc Row CapSrc No=''A''.|RL=The field MX3 three of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MX3_1033');
        Err(37, 1033);
        Check('OBS|TF=MX3e enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MX3e enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MX3e enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field MX3e enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MX3e_1033');
        Err(38, 1033);
        Check('OBS|TF=MXEmpty enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MXEmpty enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MXEmpty enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field MXEmpty enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MXEmpty_1033');
        Err(39, 1033);
        Check('OBS|TF=MX2 two Excl. VAT must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MX2 two Excl. VAT must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MX2 two Excl. VAT is bad in CapSrc Row CapSrc No=''A''.|RL=The field MX2 two Excl. VAT of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MX2_1033');
        Err(40, 1033);
        Check('OBS|TF=answer MXSub 1033 must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=answer MXSub 1033 must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=answer MXSub 1033 is bad in CapSrc Row CapSrc No=''A''.|RL=The field answer MXSub 1033 of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MXSub_1033');
        Err(41, 1033);
        Check('OBS|TF=MXSubE enu must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MXSubE enu must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MXSubE enu is bad in CapSrc Row CapSrc No=''A''.|RL=The field MXSubE enu of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MXSubE_1033');
        Err(42, 1033);
        Check('OBS|TF=LTCSQ,MXNone must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=LTCSQ,MXNone must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=LTCSQ,MXNone is bad in CapSrc Row CapSrc No=''A''.|RL=The field LTCSQ,MXNone of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MXNone_1033');
        Err(43, 1033);
        Check('OBS|TF=MXText nocomma must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=MXText nocomma must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=MXText nocomma is bad in CapSrc Row CapSrc No=''A''.|RL=The field MXText nocomma of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_MXText_1033');
    end;

    [Test]
    procedure Field_ErrorText_CaptionML_Lang1031()
    begin
        Err(27, 1031);
        Check('OBS|TF=''MPlain deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MPlain deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MPlain deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MPlain deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MPlain_1031');
        Err(28, 1031);
        Check('OBS|TF=''ML3 three'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''ML3 three'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=ML3 three is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''ML3 three'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_ML3_1031');
        Err(29, 1031);
        Check('OBS|TF=''ML3e deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''ML3e deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=ML3e deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''ML3e deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_ML3e_1031');
        Err(30, 1031);
        Check('OBS|TF=''MLEmpty deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MLEmpty deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MLEmpty deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MLEmpty deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MLEmpty_1031');
        Err(31, 1031);
        Check('OBS|TF=''ML2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''ML2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=ML2 two Excl. VAT is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''ML2 two Excl. VAT'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_ML2_1031');
        Err(32, 1031);
        Check('OBS|TF=''answer MLSub 1031'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''answer MLSub 1031'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=answer MLSub 1031 is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''answer MLSub 1031'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MLSub_1031');
        Err(33, 1031);
        Check('OBS|TF=''MLSubE deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MLSubE deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MLSubE deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MLSubE deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MLSubE_1031');
        Err(34, 1031);
        Check('OBS|TF=''LTCSQ,MLNone'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''LTCSQ,MLNone'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=LTCSQ,MLNone is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''LTCSQ,MLNone'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MLNone_1031');
        Err(35, 1031);
        Check('OBS|TF=''MLText nocomma'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MLText nocomma'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MLText nocomma is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MLText nocomma'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MLText_1031');
        Err(36, 1031);
        Check('OBS|TF=''MX3 three'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MX3 three'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MX3 three is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MX3 three'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MX3_1031');
        Err(37, 1031);
        Check('OBS|TF=''MX3e deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MX3e deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MX3e deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MX3e deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MX3e_1031');
        Err(38, 1031);
        Check('OBS|TF=''MXEmpty deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MXEmpty deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MXEmpty deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MXEmpty deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MXEmpty_1031');
        Err(39, 1031);
        Check('OBS|TF=''MX2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MX2 two Excl. VAT'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MX2 two Excl. VAT is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MX2 two Excl. VAT'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MX2_1031');
        Err(40, 1031);
        Check('OBS|TF=''answer MXSub 1031'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''answer MXSub 1031'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=answer MXSub 1031 is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''answer MXSub 1031'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MXSub_1031');
        Err(41, 1031);
        Check('OBS|TF=''MXSubE deu'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MXSubE deu'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MXSubE deu is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MXSubE deu'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MXSubE_1031');
        Err(42, 1031);
        Check('OBS|TF=''LTCSQ,MXNone'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''LTCSQ,MXNone'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=LTCSQ,MXNone is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''LTCSQ,MXNone'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MXNone_1031');
        Err(43, 1031);
        Check('OBS|TF=''MXText nocomma'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''MXText nocomma'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=MXText nocomma is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''MXText nocomma'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_MXText_1031');
    end;

    [Test]
    procedure Field_ErrorText_NoCaption_Lang1033()
    begin
        Err(44, 1033);
        Check('OBS|TF=NPlain must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NPlain must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NPlain is bad in CapSrc Row CapSrc No=''A''.|RL=The field NPlain of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NPlain_1033');
        Err(45, 1033);
        Check('OBS|TF=NL3e must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NL3e must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NL3e is bad in CapSrc Row CapSrc No=''A''.|RL=The field NL3e of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NL3e_1033');
        Err(46, 1033);
        Check('OBS|TF=NLEmpty must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NLEmpty must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NLEmpty is bad in CapSrc Row CapSrc No=''A''.|RL=The field NLEmpty of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NLEmpty_1033');
        Err(47, 1033);
        Check('OBS|TF=NLSubE must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NLSubE must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NLSubE is bad in CapSrc Row CapSrc No=''A''.|RL=The field NLSubE of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NLSubE_1033');
        Err(48, 1033);
        Check('OBS|TF=NX3e must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NX3e must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NX3e is bad in CapSrc Row CapSrc No=''A''.|RL=The field NX3e of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NX3e_1033');
        Err(49, 1033);
        Check('OBS|TF=NXEmpty must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NXEmpty must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NXEmpty is bad in CapSrc Row CapSrc No=''A''.|RL=The field NXEmpty of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NXEmpty_1033');
        Err(50, 1033);
        Check('OBS|TF=NXSubE must have a value in CapSrc Row: CapSrc No=A. It cannot be zero or empty.|TM=NXSubE must be equal to ''Z''  in CapSrc Row: CapSrc No=A. Current value is ''''.|FE=NXSubE is bad in CapSrc Row CapSrc No=''A''.|RL=The field NXSubE of table CapSrc Row contains a value (MISSING) that cannot be found in the related table (CapSrc Target).', 'Err_NXSubE_1033');
    end;

    [Test]
    procedure Field_ErrorText_NoCaption_Lang1031()
    begin
        Err(44, 1031);
        Check('OBS|TF=''NPlain [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NPlain [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NPlain [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NPlain [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NPlain_1031');
        Err(45, 1031);
        Check('OBS|TF=''NL3e [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NL3e [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NL3e [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NL3e [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NL3e_1031');
        Err(46, 1031);
        Check('OBS|TF=''NLEmpty [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NLEmpty [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NLEmpty [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NLEmpty [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NLEmpty_1031');
        Err(47, 1031);
        Check('OBS|TF=''NLSubE [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NLSubE [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NLSubE [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NLSubE [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NLSubE_1031');
        Err(48, 1031);
        Check('OBS|TF=''NX3e [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NX3e [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NX3e [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NX3e [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NX3e_1031');
        Err(49, 1031);
        Check('OBS|TF=''NXEmpty [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NXEmpty [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NXEmpty [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NXEmpty [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NXEmpty_1031');
        Err(50, 1031);
        Check('OBS|TF=''NXSubE [DE]'' muss in ''CapSrc Row [DE]'' einen Wert enthalten: ''CapSrc No [DE]=A''. Der Wert darf nicht null oder leer sein.|TM=''NXSubE [DE]'' muss in ''CapSrc Row [DE]'' gleich ''Z'' sein: ''CapSrc No [DE]=A''. Der aktuelle Wert ist ''''.|FE=NXSubE [DE] is bad in CapSrc Row [DE] CapSrc No [DE]=''A''.|RL=Das Feld ''NXSubE [DE]'' der Tabelle ''CapSrc Row [DE]'' enthält einen Wert (MISSING), der in der zugehörigen Tabelle (CapSrc Target [DE]) nicht gefunden wurde.', 'Err_NXSubE_1031');
    end;

    local procedure Err(No: Integer; L: Integer)
    var
        R: Record "LT CapSrc Row";
        RecRef: RecordRef;
    begin
        Init();
        R.FindFirst();
        RecRef.GetTable(R);
        GlobalLanguage(L);
        asserterror RecRef.Field(No).TestField();
        Out := 'OBS|TF=' + GetLastErrorText();
        asserterror RecRef.Field(No).TestField('Z');
        Out += '|TM=' + GetLastErrorText();
        asserterror RecRef.Field(No).FieldError('is bad');
        Out += '|FE=' + GetLastErrorText();
        asserterror RecRef.Field(No).Validate('MISSING');
        Out += '|RL=' + GetLastErrorText();
        GlobalLanguage(1033);
    end;

    local procedure Init()
    var
        R: Record "LT CapSrc Row";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
        R."No." := 'A';
        R.Insert();
        Commit();
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
