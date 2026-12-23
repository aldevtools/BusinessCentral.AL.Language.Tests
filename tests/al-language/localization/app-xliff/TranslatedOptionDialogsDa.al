// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT DK Row (82861) of TranslatedCaptionsDa.al, Translations/AL Language Coverage Tests.da-DK.xlf
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5.
// Facts: Message substitutes the caption. The Confirm handler receives the format string without substitution. StrMenu takes
//   no substitution values: a Variant or FieldRef.Value argument raises.
// BC versions: 27+

codeunit 78957 "LT DK Value Dialogs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Asked: Text;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Dialog_Message_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('msg_frvalue', 'da_msg_frvalue', 1030, 1033);
        Cell('msg_v', 'da_msg_v', 1030, 1033);
        Cell('msg_rowopt', 'da_msg_rowopt', 1030, 1033);
        Cell('msg_int_v', 'da_msg_int_v', 1030, 1033);
        Cell('msg_unused_v', 'da_msg_unused_v', 1030, 1033);
        Cell('msg_const_v', 'da_msg_const_v', 1030, 1033);
        Cell('msg_bare_v', 'da_msg_bare_v', 1030, 1033);
        Cell('msg_text_v', 'da_msg_text_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_msg_frvalue', 'Bogført');
        Observer.Expect('da_msg_v', 'Bogført');
        Observer.Expect('da_msg_rowopt', 'Bogført');
        Observer.Expect('da_msg_int_v', '5');
        Observer.Expect('da_msg_unused_v', 'abc');
        Observer.Expect('da_msg_const_v', '1');
        Observer.Expect('da_msg_bare_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_msg_bare_v|code', 'TypeConversion');
        Observer.Expect('da_msg_text_v', 'hello');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Msg')]
    procedure Dialog_Message_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('msg_frvalue', 'en_msg_frvalue', 1033, 1030);
        Cell('msg_v', 'en_msg_v', 1033, 1030);
        Cell('msg_rowopt', 'en_msg_rowopt', 1033, 1030);
        Cell('msg_int_v', 'en_msg_int_v', 1033, 1030);
        Cell('msg_unused_v', 'en_msg_unused_v', 1033, 1030);
        Cell('msg_const_v', 'en_msg_const_v', 1033, 1030);
        Cell('msg_bare_v', 'en_msg_bare_v', 1033, 1030);
        Cell('msg_text_v', 'en_msg_text_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_msg_frvalue', 'Posted Cap');
        Observer.Expect('en_msg_v', 'Posted Cap');
        Observer.Expect('en_msg_rowopt', 'Posted Cap');
        Observer.Expect('en_msg_int_v', '5');
        Observer.Expect('en_msg_unused_v', 'abc');
        Observer.Expect('en_msg_const_v', '1');
        Observer.Expect('en_msg_bare_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_msg_bare_v|code', 'TypeConversion');
        Observer.Expect('en_msg_text_v', 'hello');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cnf')]
    procedure Dialog_Confirm_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('cnf_frvalue', 'da_cnf_frvalue', 1030, 1033);
        Cell('cnf_v', 'da_cnf_v', 1030, 1033);
        Cell('cnf_rowopt', 'da_cnf_rowopt', 1030, 1033);
        Cell('cnf_int_v', 'da_cnf_int_v', 1030, 1033);
        Cell('cnf_int_literal', 'da_cnf_int_literal', 1030, 1033);
        Cell('cnf_const_v', 'da_cnf_const_v', 1030, 1033);
        Cell('cnf_text_v', 'da_cnf_text_v', 1030, 1033);
        Cell('cnf_int_var', 'da_cnf_int_var', 1030, 1033);
        Cell('cnf_bare_v', 'da_cnf_bare_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_cnf_frvalue', '%1');
        Observer.Expect('da_cnf_v', '%1');
        Observer.Expect('da_cnf_rowopt', '%1');
        Observer.Expect('da_cnf_int_v', '%1');
        Observer.Expect('da_cnf_int_literal', '%1');
        Observer.Expect('da_cnf_const_v', '%1');
        Observer.Expect('da_cnf_text_v', '%1');
        Observer.Expect('da_cnf_int_var', 'x %1 y');
        Observer.Expect('da_cnf_bare_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_cnf_bare_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cnf')]
    procedure Dialog_Confirm_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('cnf_frvalue', 'en_cnf_frvalue', 1033, 1030);
        Cell('cnf_v', 'en_cnf_v', 1033, 1030);
        Cell('cnf_rowopt', 'en_cnf_rowopt', 1033, 1030);
        Cell('cnf_int_v', 'en_cnf_int_v', 1033, 1030);
        Cell('cnf_int_literal', 'en_cnf_int_literal', 1033, 1030);
        Cell('cnf_const_v', 'en_cnf_const_v', 1033, 1030);
        Cell('cnf_text_v', 'en_cnf_text_v', 1033, 1030);
        Cell('cnf_int_var', 'en_cnf_int_var', 1033, 1030);
        Cell('cnf_bare_v', 'en_cnf_bare_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_cnf_frvalue', '%1');
        Observer.Expect('en_cnf_v', '%1');
        Observer.Expect('en_cnf_rowopt', '%1');
        Observer.Expect('en_cnf_int_v', '%1');
        Observer.Expect('en_cnf_int_literal', '%1');
        Observer.Expect('en_cnf_const_v', '%1');
        Observer.Expect('en_cnf_text_v', '%1');
        Observer.Expect('en_cnf_int_var', 'x %1 y');
        Observer.Expect('en_cnf_bare_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_cnf_bare_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_StrMenu_Danish_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('menu_options_v', 'da_menu_options_v', 1030, 1033);
        Cell('menu_instr_v', 'da_menu_instr_v', 1030, 1033);
        Cell('menu_instr_frvalue', 'da_menu_instr_frvalue', 1030, 1033);
        Cell('menu_instr_rowopt', 'da_menu_instr_rowopt', 1030, 1033);
        Cell('menu_instr_int_v', 'da_menu_instr_int_v', 1030, 1033);
        Cell('menu_pct_options', 'da_menu_pct_options', 1030, 1033);
        Cell('menu_options_int_v', 'da_menu_options_int_v', 1030, 1033);
        GlobalLanguage(Original);
        Observer.Expect('da_menu_options_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_menu_options_v|code', 'TypeConversion');
        Observer.Expect('da_menu_instr_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_menu_instr_v|code', 'TypeConversion');
        Observer.Expect('da_menu_instr_frvalue|text', 'Der kan ikke konverteres fra Microsoft.Dynamics.Nav.Runtime.NavOption til System.String.');
        Observer.Expect('da_menu_instr_frvalue|code', 'Conversion');
        Observer.Expect('da_menu_instr_rowopt|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_menu_instr_rowopt|code', 'TypeConversion');
        Observer.Expect('da_menu_instr_int_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_menu_instr_int_v|code', 'TypeConversion');
        Observer.Expect('da_menu_pct_options|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_menu_pct_options|code', 'TypeConversion');
        Observer.Expect('da_menu_options_int_v|text', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.');
        Observer.Expect('da_menu_options_int_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Dialog_StrMenu_English_1()
    var
        Original: Integer;
    begin
        Original := GlobalLanguage();
        Cell('menu_options_v', 'en_menu_options_v', 1033, 1030);
        Cell('menu_instr_v', 'en_menu_instr_v', 1033, 1030);
        Cell('menu_instr_frvalue', 'en_menu_instr_frvalue', 1033, 1030);
        Cell('menu_instr_rowopt', 'en_menu_instr_rowopt', 1033, 1030);
        Cell('menu_instr_int_v', 'en_menu_instr_int_v', 1033, 1030);
        Cell('menu_pct_options', 'en_menu_pct_options', 1033, 1030);
        Cell('menu_options_int_v', 'en_menu_options_int_v', 1033, 1030);
        GlobalLanguage(Original);
        Observer.Expect('en_menu_options_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_menu_options_v|code', 'TypeConversion');
        Observer.Expect('en_menu_instr_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_menu_instr_v|code', 'TypeConversion');
        Observer.Expect('en_menu_instr_frvalue|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.String.');
        Observer.Expect('en_menu_instr_frvalue|code', 'Conversion');
        Observer.Expect('en_menu_instr_rowopt|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_menu_instr_rowopt|code', 'TypeConversion');
        Observer.Expect('en_menu_instr_int_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_menu_instr_int_v|code', 'TypeConversion');
        Observer.Expect('en_menu_pct_options|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_menu_pct_options|code', 'TypeConversion');
        Observer.Expect('en_menu_options_int_v|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('en_menu_options_int_v|code', 'TypeConversion');
        Observer.Verify();
    end;

    local procedure Cell(Name: Text; ObservedName: Text; Lang: Integer; Other: Integer)
    var
        R: Text;
    begin
        GlobalLanguage(Lang);
        if Run(Name, Lang, Other, R) then
            Observer.Observe(ObservedName, R)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure Run(Name: Text; Lang: Integer; Other: Integer; var R: Text)
    var
        Row: Record "LT DK Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        W: Variant;
        N: Variant;
        I: Integer;
    begin
        Row.Init();
        Row.Opt := Row.Opt::Posted;
        RR.GetTable(Row);
        FR := RR.Field(3);
        V := FR.Value;
        Row.Reset();
        case Name of
            'msg_frvalue':
                begin
                    Asked := '<no handler>';
                    Message('%1', FR.Value);
                    R := Asked;
                end;
            'msg_v':
                begin
                    Asked := '<no handler>';
                    Message('%1', V);
                    R := Asked;
                end;
            'msg_rowopt':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    Message('%1', W);
                    R := Asked;
                end;
            'msg_int_v':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    Message('%1', N);
                    R := Asked;
                end;
            'msg_unused_v':
                begin
                    Asked := '<no handler>';
                    Message('abc', V);
                    R := Asked;
                end;
            'msg_const_v':
                begin
                    Asked := '<no handler>';
                    W := Row.Opt::Posted;
                    Message('%1', W);
                    R := Asked;
                end;
            'msg_bare_v':
                begin
                    Asked := '<no handler>';
                    Message(V);
                    R := Asked;
                end;
            'msg_text_v':
                begin
                    Asked := '<no handler>';
                    W := 'hello';
                    Message('%1', W);
                    R := Asked;
                end;
            'cnf_frvalue':
                begin
                    Asked := '<no handler>';
                    if Confirm('%1', false, FR.Value) then;
                    R := Asked;
                end;
            'cnf_v':
                begin
                    Asked := '<no handler>';
                    if Confirm('%1', false, V) then;
                    R := Asked;
                end;
            'cnf_rowopt':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    if Confirm('%1', false, W) then;
                    R := Asked;
                end;
            'cnf_int_v':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    if Confirm('%1', false, N) then;
                    R := Asked;
                end;
            'cnf_int_literal':
                begin
                    Asked := '<no handler>';
                    if Confirm('%1', false, 5) then;
                    R := Asked;
                end;
            'cnf_const_v':
                begin
                    Asked := '<no handler>';
                    W := Row.Opt::Posted;
                    if Confirm('%1', false, W) then;
                    R := Asked;
                end;
            'cnf_text_v':
                begin
                    Asked := '<no handler>';
                    W := 'hello';
                    if Confirm('%1', false, W) then;
                    R := Asked;
                end;
            'cnf_int_var':
                begin
                    Asked := '<no handler>';
                    I := 5;
                    if Confirm('x %1 y', true, I) then;
                    R := Asked;
                end;
            'cnf_bare_v':
                begin
                    Asked := '<no handler>';
                    if Confirm(V) then;
                    R := Asked;
                end;
            'menu_options_v':
                begin
                    Asked := '<no handler>';
                    if StrMenu(V) = 0 then;
                    R := Asked;
                end;
            'menu_instr_v':
                begin
                    Asked := '<no handler>';
                    if StrMenu('A,B', 1, V) = 0 then;
                    R := Asked;
                end;
            'menu_instr_frvalue':
                begin
                    Asked := '<no handler>';
                    if StrMenu('A,B', 1, FR.Value) = 0 then;
                    R := Asked;
                end;
            'menu_instr_rowopt':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    if StrMenu('A,B', 1, W) = 0 then;
                    R := Asked;
                end;
            'menu_instr_int_v':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    if StrMenu('A,B', 1, N) = 0 then;
                    R := Asked;
                end;
            'menu_pct_options':
                begin
                    Asked := '<no handler>';
                    if StrMenu('%1', 1, V) = 0 then;
                    R := Asked;
                end;
            'menu_options_int_v':
                begin
                    Asked := '<no handler>';
                    N := 5;
                    W := Row.Opt::Posted;
                    Row.Opt := Row.Opt::Posted;
                    W := Row.Opt;
                    if StrMenu(N) = 0 then;
                    R := Asked;
                end;
        end;
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Asked := Message;
    end;

    [ConfirmHandler]
    procedure Cnf(Question: Text[1024]; var Reply: Boolean)
    begin
        Asked := Question;
        Reply := true;
    end;
}
