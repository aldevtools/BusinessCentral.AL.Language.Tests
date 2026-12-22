// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-fielderror-joker-errorinfo-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 76140, 76141 and codeunits 76142, 76143
// Probe: al-runner issue 10599. Measured on BC 28.5 (Linux container); BC 27 and 29 by the corpus CI matrix.
// Facts: GetLastErrorText(true) after Record.FieldError(Field, ErrorInfo) and FieldRef.FieldError(ErrorInfo) with a message is
// "FieldError on field <table caption>.<field caption>": the message is never shown, whatever form it has (literal, variable,
// label, TextConst, computed, set through the Message property), whatever Collectible, DataClassification, Title,
// DetailedMessage, ErrorType or the record argument say, on any field type, blank or filled. An empty message gives the same
// text as no message ("FieldError for incorrect value of ..." / "... for unspecified value of ..."). Collected in an
// ErrorBehavior(Collect) procedure, the error raised at the end of the scope has the code Dialog and the flag answers the
// not-classified text.
// BC versions: 28 (27 and 29 by CI)

// local object: the probed captions, key and field types are these tables' own
table 76140 "LT EXI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; "Posting Date"; Date) { }
        field(5; Amount; Decimal) { }
        field(6; Flag; Boolean) { }
        field(7; Kind; Option) { OptionMembers = First,Second; }
    }

    keys { key(PK; Code) { Clustered = true; } }
}

table 76141 "LT EXI Captioned"
{
    DataClassification = SystemMetadata;
    Caption = 'Shown Table Caption';

    fields
    {
        field(1; Code1; Code[10]) { Caption = 'Shown Code'; }
        field(2; "Line No."; Integer) { Caption = 'Shown Line'; }
        field(3; Kind; Text[10]) { Caption = 'Shown Kind'; }
    }

    keys { key(PK; Code1, "Line No.") { Clustered = true; } }
}

codeunit 76143 "LT EXI Raiser"
{
    trigger OnRun()
    var
        Row: Record "LT EXI Row";
    begin
        Row.Name := 'Actual';
        Row.FieldError(Name, ErrorInfo.Create('literal message', true));
    end;
}

codeunit 76142 "LT EXI FieldError Info"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        MsgLbl: Label 'label message';
        MsgConst: TextConst ENU = 'text const message';
        MsgPct: Label 'value %1 is wrong', Comment = '%1 = value';
        RangeLbl: Label 'is not within your range of allowed values';

    local procedure Forms(Name: Text)
    begin
        Observer.Observe(Name + '_true', GetLastErrorText(true));
        Observer.Observe(Name + '_false', GetLastErrorText(false));
        Observer.Observe(Name + '_code', GetLastErrorCode());
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryField(var Row: Record "LT EXI Row"; UseLabel: Boolean)
    begin
        if UseLabel then
            Row.FieldError(Name, ErrorInfo.Create(MsgLbl, true))
        else
            Row.FieldError(Name, ErrorInfo.Create('literal message', true));
    end;

    local procedure RaiseField(var Row: Record "LT EXI Row")
    begin
        Row.FieldError(Name, ErrorInfo.Create('literal message', true));
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectOne(var Row: Record "LT EXI Row")
    begin
        Row.FieldError(Name, ErrorInfo.Create('literal message', true));
    end;

    [TryFunction]
    local procedure TryCollectOne(var Row: Record "LT EXI Row")
    begin
        CollectOne(Row);
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure CollectAndRead(var Row: Record "LT EXI Row")
    var
        Errors: List of [ErrorInfo];
    begin
        Row.FieldError(Name, ErrorInfo.Create('literal message', true));
        Errors := GetCollectedErrors(true);
        Observer.Observe('collected_count', Format(Errors.Count()));
        Observer.Observe('collected_message', Errors.Get(1).Message);
        Observer.Observe('collected_last_true', GetLastErrorText(true));
        Observer.Observe('collected_last_code', GetLastErrorCode());
    end;

    [Test]
    procedure CreateLiteral()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        asserterror Row.FieldError(Name, ErrorInfo.Create('literal message', true));
        Forms('collectible');
        asserterror Row.FieldError(Name, ErrorInfo.Create('literal message', false));
        Forms('notcollectible');
        asserterror Row.FieldError(Name, ErrorInfo.Create('literal message'));
        Forms('onearg');
        Observer.Expect('collectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('collectible_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('collectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('notcollectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('notcollectible_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('notcollectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('onearg_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('onearg_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('onearg_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure CreateVariable()
    var
        Row: Record "LT EXI Row";
        Msg: Text;
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Msg := 'variable message';
        asserterror Row.FieldError(Name, ErrorInfo.Create(Msg, true));
        Forms('collectible');
        asserterror Row.FieldError(Name, ErrorInfo.Create(Msg, false));
        Forms('notcollectible');
        asserterror Row.FieldError(Name, ErrorInfo.Create(Msg));
        Forms('onearg');
        Observer.Expect('collectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('collectible_false', 'Name variable message in LT EXI Row Code=''R1''.');
        Observer.Expect('collectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('notcollectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('notcollectible_false', 'Name variable message in LT EXI Row Code=''R1''.');
        Observer.Expect('notcollectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('onearg_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('onearg_false', 'Name variable message in LT EXI Row Code=''R1''.');
        Observer.Expect('onearg_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure CreateLabel()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        asserterror Row.FieldError(Name, ErrorInfo.Create(MsgLbl, true));
        Forms('collectible');
        asserterror Row.FieldError(Name, ErrorInfo.Create(MsgLbl, false));
        Forms('notcollectible');
        asserterror Row.FieldError(Name, ErrorInfo.Create(MsgLbl));
        Forms('onearg');
        asserterror Row.FieldError(Name, ErrorInfo.Create(MsgConst, true));
        Forms('textconst');
        Observer.Expect('collectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('collectible_false', 'Name label message in LT EXI Row Code=''R1''.');
        Observer.Expect('collectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('notcollectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('notcollectible_false', 'Name label message in LT EXI Row Code=''R1''.');
        Observer.Expect('notcollectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('onearg_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('onearg_false', 'Name label message in LT EXI Row Code=''R1''.');
        Observer.Expect('onearg_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('textconst_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('textconst_false', 'Name text const message in LT EXI Row Code=''R1''.');
        Observer.Expect('textconst_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure CreateComputed()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        asserterror Row.FieldError(Name, ErrorInfo.Create('concat ' + Row.Name, true));
        Forms('concat');
        asserterror Row.FieldError(Name, ErrorInfo.Create(StrSubstNo(MsgPct, Row.Name), true));
        Forms('strsubstno');
        asserterror Row.FieldError(Name, ErrorInfo.Create(StrSubstNo(MsgPct, Row.Name)));
        Forms('strsubstno_one');
        Observer.Expect('concat_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('concat_false', 'Name concat Actual in LT EXI Row Code=''R1''.');
        Observer.Expect('concat_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('strsubstno_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('strsubstno_false', 'Name value Actual is wrong in LT EXI Row Code=''R1''.');
        Observer.Expect('strsubstno_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('strsubstno_one_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('strsubstno_one_false', 'Name value Actual is wrong in LT EXI Row Code=''R1''.');
        Observer.Expect('strsubstno_one_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure MessageProperty()
    var
        Row: Record "LT EXI Row";
        Info: ErrorInfo;
        Msg: Text;
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Clear(Info);
        Info.Message := 'property literal';
        asserterror Row.FieldError(Name, Info);
        Forms('literal_fresh');
        Info := ErrorInfo.Create();
        Info.Message := MsgLbl;
        asserterror Row.FieldError(Name, Info);
        Forms('label');
        Msg := 'property variable';
        Info := ErrorInfo.Create();
        Info.Message := Msg;
        asserterror Row.FieldError(Name, Info);
        Forms('variable');
        Info := ErrorInfo.Create('first', true);
        Info.Message := 'second';
        asserterror Row.FieldError(Name, Info);
        Forms('overwritten');
        Observer.Expect('literal_fresh_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('literal_fresh_false', 'Name property literal in LT EXI Row Code=''R1''.');
        Observer.Expect('literal_fresh_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('label_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('label_false', 'Name label message in LT EXI Row Code=''R1''.');
        Observer.Expect('label_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('variable_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('variable_false', 'Name property variable in LT EXI Row Code=''R1''.');
        Observer.Expect('variable_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('overwritten_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('overwritten_false', 'Name second in LT EXI Row Code=''R1''.');
        Observer.Expect('overwritten_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure SetAfterCreate()
    var
        Row: Record "LT EXI Row";
        Info: ErrorInfo;
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Info := ErrorInfo.Create('literal message', true);
        asserterror Row.FieldError(Name, Info);
        Forms('held');
        asserterror Row.FieldError(Name, Info);
        Forms('held_again');
        Info.DataClassification := DataClassification::SystemMetadata;
        asserterror Row.FieldError(Name, Info);
        Forms('systemmetadata');
        Info.DataClassification := DataClassification::CustomerContent;
        asserterror Row.FieldError(Name, Info);
        Forms('customercontent');
        Info := ErrorInfo.Create('literal message', true);
        Info.Title := 'a title';
        Info.DetailedMessage := 'details';
        asserterror Row.FieldError(Name, Info);
        Forms('title_detail');
        Info := ErrorInfo.Create('literal message', true);
        Info.ErrorType := ErrorType::Internal;
        asserterror Row.FieldError(Name, Info);
        Forms('internal');
        Observer.Expect('held_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('held_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('held_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('held_again_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('held_again_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('held_again_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('systemmetadata_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('systemmetadata_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('systemmetadata_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('customercontent_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('customercontent_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('customercontent_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('title_detail_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('title_detail_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('title_detail_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('internal_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('internal_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('internal_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure CreateWithRecord()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        asserterror Row.FieldError(Name, ErrorInfo.Create('with record', true, Row));
        Forms('record');
        asserterror Row.FieldError(Name, ErrorInfo.Create('with record', false, Row, Row.FieldNo(Name)));
        Forms('record_fieldno');
        Observer.Expect('record_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('record_false', 'Name with record in LT EXI Row Code=''R1''.');
        Observer.Expect('record_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('record_fieldno_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('record_fieldno_false', 'Name with record in LT EXI Row Code=''R1''.');
        Observer.Expect('record_fieldno_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyMessage()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        asserterror Row.FieldError(Name, ErrorInfo.Create('', true));
        Forms('empty_literal');
        asserterror Row.FieldError(Name, ErrorInfo.Create());
        Forms('create_none');
        Row.Name := '';
        asserterror Row.FieldError(Name, ErrorInfo.Create('', true));
        Forms('blank_empty');
        asserterror Row.FieldError(Name, ErrorInfo.Create('literal message', true));
        Forms('blank_message');
        Observer.Expect('empty_literal_true', 'FieldError for incorrect value of LT EXI Row.Name');
        Observer.Expect('empty_literal_false', 'Name must not be Actual in LT EXI Row Code=''R1''.');
        Observer.Expect('empty_literal_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('create_none_true', 'FieldError for incorrect value of LT EXI Row.Name');
        Observer.Expect('create_none_false', 'Name must not be Actual in LT EXI Row Code=''R1''.');
        Observer.Expect('create_none_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blank_empty_true', 'FieldError for unspecified value of LT EXI Row.Name');
        Observer.Expect('blank_empty_false', 'You must specify Name in LT EXI Row Code=''R1''.');
        Observer.Expect('blank_empty_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blank_message_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('blank_message_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('blank_message_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTypes()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Row.Qty := 5;
        Row."Posting Date" := DMY2Date(2, 3, 2025);
        Row.Amount := 1.5;
        Row.Kind := Row.Kind::Second;
        Row.Flag := true;
        asserterror Row.FieldError(Code, ErrorInfo.Create('literal message', true));
        Forms('code');
        asserterror Row.FieldError(Qty, ErrorInfo.Create('literal message', true));
        Forms('qty');
        asserterror Row.FieldError("Posting Date", ErrorInfo.Create('literal message', true));
        Forms('date');
        asserterror Row.FieldError(Amount, ErrorInfo.Create('literal message', true));
        Forms('amount');
        asserterror Row.FieldError(Kind, ErrorInfo.Create('literal message', true));
        Forms('option');
        asserterror Row.FieldError(Flag, ErrorInfo.Create('literal message', true));
        Forms('flag');
        Observer.Expect('code_true', 'FieldError on field LT EXI Row.Code');
        Observer.Expect('code_false', 'Code literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('code_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('qty_true', 'FieldError on field LT EXI Row.Qty');
        Observer.Expect('qty_false', 'Qty literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('qty_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('date_true', 'FieldError on field LT EXI Row.Posting Date');
        Observer.Expect('date_false', 'Posting Date literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('date_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('amount_true', 'FieldError on field LT EXI Row.Amount');
        Observer.Expect('amount_false', 'Amount literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('amount_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('option_true', 'FieldError on field LT EXI Row.Kind');
        Observer.Expect('option_false', 'Kind literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('option_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('flag_true', 'FieldError on field LT EXI Row.Flag');
        Observer.Expect('flag_false', 'Flag literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('flag_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure BlankRow()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        asserterror Row.FieldError(Code, ErrorInfo.Create('literal message', true));
        Forms('blankcode');
        asserterror Row.FieldError(Qty, ErrorInfo.Create('literal message', true));
        Forms('blankqty');
        asserterror Row.FieldError("Posting Date", ErrorInfo.Create('literal message', true));
        Forms('blankdate');
        asserterror Row.FieldError(Kind, ErrorInfo.Create('literal message', true));
        Forms('blankoption');
        asserterror Row.FieldError(Name, ErrorInfo.Create('literal message', true));
        Forms('blankname');
        Observer.Expect('blankcode_true', 'FieldError on field LT EXI Row.Code');
        Observer.Expect('blankcode_false', 'Code literal message in LT EXI Row Code=''''.');
        Observer.Expect('blankcode_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blankqty_true', 'FieldError on field LT EXI Row.Qty');
        Observer.Expect('blankqty_false', 'Qty literal message in LT EXI Row Code=''''.');
        Observer.Expect('blankqty_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blankdate_true', 'FieldError on field LT EXI Row.Posting Date');
        Observer.Expect('blankdate_false', 'Posting Date literal message in LT EXI Row Code=''''.');
        Observer.Expect('blankdate_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blankoption_true', 'FieldError on field LT EXI Row.Kind');
        Observer.Expect('blankoption_false', 'Kind literal message in LT EXI Row Code=''''.');
        Observer.Expect('blankoption_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('blankname_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('blankname_false', 'Name literal message in LT EXI Row Code=''''.');
        Observer.Expect('blankname_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure CaptionsAndKeys()
    var
        Row: Record "LT EXI Row";
        Cap: Record "LT EXI Captioned";
        TempRow: Record "LT EXI Row" temporary;
    begin
        Clear(Observer);
        Cap.Code1 := 'A';
        Cap."Line No." := 10000;
        Cap.Kind := 'x';
        asserterror Cap.FieldError(Kind, ErrorInfo.Create('literal message', true));
        Forms('captioned');
        asserterror Cap.FieldError(Kind, 'literal text');
        Forms('captioned_text');
        asserterror Cap.FieldError(Kind);
        Forms('captioned_notext');
        asserterror Cap.FieldError("Line No.", ErrorInfo.Create('literal message', true));
        Forms('quoted_field');
        Clear(Cap);
        asserterror Cap.FieldError(Kind, ErrorInfo.Create('literal message', true));
        Forms('captioned_blank');
        TempRow.Name := 'Actual';
        asserterror TempRow.FieldError(Name, ErrorInfo.Create('literal message', true));
        Forms('temporary_nokey');
        Observer.Expect('captioned_true', 'FieldError on field Shown Table Caption.Shown Kind');
        Observer.Expect('captioned_false', 'Shown Kind literal message in Shown Table Caption Shown Code=''A'',Shown Line=''10000''.');
        Observer.Expect('captioned_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('captioned_text_true', 'FieldError on field Shown Table Caption.Shown Kind, message: Use FIELDERROR with a text constant to improve Telemetry details.');
        Observer.Expect('captioned_text_false', 'Shown Kind literal text in Shown Table Caption Shown Code=''A'',Shown Line=''10000''.');
        Observer.Expect('captioned_text_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('captioned_notext_true', 'FieldError for incorrect value of Shown Table Caption.Shown Kind');
        Observer.Expect('captioned_notext_false', 'Shown Kind must not be x in Shown Table Caption Shown Code=''A'',Shown Line=''10000''.');
        Observer.Expect('captioned_notext_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('quoted_field_true', 'FieldError on field Shown Table Caption.Shown Line');
        Observer.Expect('quoted_field_false', 'Shown Line literal message in Shown Table Caption Shown Code=''A'',Shown Line=''10000''.');
        Observer.Expect('quoted_field_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('captioned_blank_true', 'FieldError on field Shown Table Caption.Shown Kind');
        Observer.Expect('captioned_blank_false', 'Shown Kind literal message in Shown Table Caption Shown Code='''',Shown Line=''0''.');
        Observer.Expect('captioned_blank_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('temporary_nokey_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('temporary_nokey_false', 'Name literal message in LT EXI Row Code=''''.');
        Observer.Expect('temporary_nokey_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefForms()
    var
        Row: Record "LT EXI Row";
        Ref: RecordRef;
        FRef: FieldRef;
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        Ref.GetTable(Row);
        FRef := Ref.Field(Row.FieldNo(Name));
        asserterror FRef.FieldError(ErrorInfo.Create('literal message', true));
        Forms('literal');
        asserterror FRef.FieldError(ErrorInfo.Create('literal message'));
        Forms('literal_one');
        asserterror FRef.FieldError(ErrorInfo.Create(MsgLbl, true));
        Forms('label');
        asserterror FRef.FieldError('literal text');
        Forms('text_literal');
        Observer.Expect('literal_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('literal_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('literal_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('literal_one_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('literal_one_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('literal_one_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('label_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('label_false', 'Name label message in LT EXI Row Code=''R1''.');
        Observer.Expect('label_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('text_literal_true', 'FieldError on field LT EXI Row.Name, message: Use FIELDERROR with a text constant to improve Telemetry details.');
        Observer.Expect('text_literal_false', 'Name literal text in LT EXI Row Code=''R1''.');
        Observer.Expect('text_literal_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure TryAndProcedure()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        if not TryField(Row, false) then
            Forms('try_collectible');
        if not TryField(Row, true) then
            Forms('try_label');
        asserterror RaiseField(Row);
        Forms('procedure');
        asserterror Codeunit.Run(Codeunit::"LT EXI Raiser");
        Forms('codeunitrun');
        Observer.Expect('try_collectible_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('try_collectible_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('try_collectible_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('try_label_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('try_label_false', 'Name label message in LT EXI Row Code=''R1''.');
        Observer.Expect('try_label_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('procedure_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('procedure_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('procedure_code', 'NCLCSRTS:TableErrorStr');
        Observer.Expect('codeunitrun_true', 'FieldError on field LT EXI Row.Name');
        Observer.Expect('codeunitrun_false', 'Name literal message in LT EXI Row Code=''''.');
        Observer.Expect('codeunitrun_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure CollectScope()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'R1';
        Row.Name := 'Actual';
        asserterror CollectOne(Row);
        Forms('scope_end');
        if not TryCollectOne(Row) then
            Forms('scope_end_try');
        CollectAndRead(Row);
        Observer.Expect('scope_end_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('scope_end_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('scope_end_code', 'Dialog');
        Observer.Expect('scope_end_try_true', 'Message not shown because the NavBaseException constructor was used without privacy classification');
        Observer.Expect('scope_end_try_false', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('scope_end_try_code', 'Dialog');
        Observer.Expect('collected_count', '1');
        Observer.Expect('collected_message', 'Name literal message in LT EXI Row Code=''R1''.');
        Observer.Expect('collected_last_true', '');
        Observer.Expect('collected_last_code', '');
        Observer.Verify();
    end;

    [Test]
    procedure BaseStyle()
    var
        Row: Record "LT EXI Row";
    begin
        Clear(Observer);
        Row.Code := 'A';
        Row."Posting Date" := DMY2Date(2, 3, 2025);
        asserterror Row.FieldError("Posting Date", ErrorInfo.Create(RangeLbl, true));
        Forms('posting_date');
        Observer.Expect('posting_date_true', 'FieldError on field LT EXI Row.Posting Date');
        Observer.Expect('posting_date_false', 'Posting Date is not within your range of allowed values in LT EXI Row Code=''A''.');
        Observer.Expect('posting_date_code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;
}
