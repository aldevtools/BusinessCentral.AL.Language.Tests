// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-istextconstant-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app); own objects 83455-83458
// local object: own event publisher, subscriber and log codeunits. Label_RecordField uses the table "BV2 Dec Pk" (83401) of
//   record/DecimalKeyCutWriteRoutes.al.
// Probe: written against local BC 28.5 on Linux (standalone app); every literal asserted is what that tier produced.
// Facts: a Label (or TextConst) put into a Variant by assignment, as an argument, a return value or an event argument is a TextConstant;
// once it passed through a Text or Code value, a list of Text or a string function it is Text or Code.
// Version differences: none measured (27 and 29 by the CI of the pull request).
// BC versions: 27+

codeunit 83455 "BV2 Label Variant"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalLbl: Label 'global label';
        LockedLbl: Label 'locked label', Locked = true;
        MaxLbl: Label 'max label', MaxLength = 20;
        CommentLbl: Label 'with %1', Comment = '%1 = a value';
        GlobalTc: TextConst ENU = 'text const';

    [Test]
    procedure Label_Global()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := GlobalLbl;
        Observer.Observe('kind', Kind(V));
        Observer.Observe('format', Format(V));
        Observer.Observe('format9', Format(V, 0, 9));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Expect('format', 'global label');
        Observer.Expect('format9', 'global label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_GlobalLocked()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := LockedLbl;
        Observer.Observe('kind', Kind(V));
        Observer.Observe('format', Format(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Expect('format', 'locked label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_GlobalMaxLength()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := MaxLbl;
        Observer.Observe('kind', Kind(V));
        Observer.Observe('format', Format(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Expect('format', 'max label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_GlobalComment()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := CommentLbl;
        Observer.Observe('kind', Kind(V));
        Observer.Observe('format', Format(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Expect('format', 'with %1');
        Observer.Verify();
    end;

    [Test]
    procedure Label_LocalLocked()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        LLocked: Label 'local locked', Locked = true;
    begin
        V := LLocked;
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_GlobalTextConst()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := GlobalTc;
        Observer.Observe('kind', Kind(V));
        Observer.Observe('format', Format(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Expect('format', 'text const');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentToVariant_Local()
    var
        Observer: Codeunit "Probe Observer";
        Lbl: Label 'local';
    begin
        Observer.Observe('kind', Kind(Lbl));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentToVariant_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kind', Kind(GlobalLbl));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentToVariant_Locked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kind', Kind(LockedLbl));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentToVariant_TextConst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kind', Kind(GlobalTc));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentToText_ThenVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kind', KindOfText(GlobalLbl));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentToCode_ThenVariant()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kind', KindOfCode(GlobalLbl));
        Observer.Expect('kind', 'Code,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentForwarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('kind', Forward(GlobalLbl));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ArgumentTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('first', Two(GlobalLbl, GlobalLbl));
        Observer.Expect('first', 'TextConstant,Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ReturnedAsVariant()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := ReturnLbl();
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ReturnedAsText()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := ReturnText();
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ReturnedByOtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Src: Codeunit "BV2 Label Source";
    begin
        V := Src.GetVariant();
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_VarVariantParameter()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Fill(V);
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_VariantCopy()
    var
        Observer: Codeunit "Probe Observer";
        V, V2: Variant;
    begin
        V := GlobalLbl;
        V2 := V;
        Observer.Observe('kind', Kind(V2));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_InVariantArray()
    var
        Observer: Codeunit "Probe Observer";
        Arr: array[2] of Variant;
    begin
        Arr[2] := GlobalLbl;
        Observer.Observe('kind', Kind(Arr[2]));
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_FromTextList()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Li: List of [Text];
    begin
        Li.Add(GlobalLbl);
        V := Li.Get(1);
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_Concatenated()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := GlobalLbl + 'x';
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_StrSubstNo()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := StrSubstNo(GlobalLbl);
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_CopyStr()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := CopyStr(GlobalLbl, 1);
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_TextVariable()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        T: Text;
    begin
        T := GlobalLbl;
        V := T;
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ToText()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        T: Text;
    begin
        V := GlobalLbl;
        T := V;
        Observer.Observe('text', T);
        Observer.Expect('text', 'global label');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ToCode()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        C: Code[30];
    begin
        V := GlobalLbl;
        C := V;
        Observer.Observe('code', C);
        Observer.Expect('code', 'GLOBAL LABEL');
        Observer.Verify();
    end;

    [Test]
    procedure Label_ToShortText()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        T: Text[3];
    begin
        V := GlobalLbl;
        asserterror T := V;
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'The length of the string is 12, but it must be less than or equal to 3 characters. Value: global label');
        Observer.Expect('err|code', 'StringLengthExceeded');
        Observer.Verify();
    end;

    [Test]
    procedure Label_EqualsLiteral()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        T: Text;
    begin
        V := GlobalLbl;
        T := V;
        Observer.Observe('eq', Format(T = 'global label'));
        Observer.Observe('strlen', Format(StrLen(Format(V))));
        Observer.Expect('eq', 'Yes');
        Observer.Expect('strlen', '12');
        Observer.Verify();
    end;

    [Test]
    procedure Label_TextAfterLabel()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        V := GlobalLbl;
        V := 'x';
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Char,WideChar,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_EventVariantParameter()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "BV2 Label Source";
        Log: Codeunit "BV2 Label Log";
    begin
        Pub.RaiseVariant(GlobalLbl);
        Observer.Observe('kind', Log.Get());
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_EventVariantLocalLabel()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "BV2 Label Source";
        Log: Codeunit "BV2 Label Log";
    begin
        Pub.RaiseOwn();
        Observer.Observe('kind', Log.Get());
        Observer.Expect('kind', 'TextConstant,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_EventTextParameter()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "BV2 Label Source";
        Log: Codeunit "BV2 Label Log";
    begin
        Pub.RaiseText(GlobalLbl);
        Observer.Observe('kind', Log.Get());
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    [Test]
    procedure Label_RecordField()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Row: Record "BV2 Dec Pk";
    begin
        Row.Init(); Row.Info := GlobalLbl;
        V := Row.Info;
        Observer.Observe('kind', Kind(V));
        Observer.Expect('kind', 'Text,');
        Observer.Verify();
    end;

    local procedure Kind(V: Variant) R: Text
    begin
        if V.IsAction() then R += 'Action,';
        if V.IsAutomation() then R += 'Automation,';
        if V.IsBigInteger() then R += 'BigInteger,';
        if V.IsBinary() then R += 'Binary,';
        if V.IsBoolean() then R += 'Boolean,';
        if V.IsByte() then R += 'Byte,';
        if V.IsChar() then R += 'Char,';
        if V.IsClientType() then R += 'ClientType,';
        if V.IsCode() then R += 'Code,';
        if V.IsCodeunit() then R += 'Codeunit,';
        if V.IsDataClassification() then R += 'DataClassification,';
        if V.IsDataClassificationType() then R += 'DataClassificationType,';
        if V.IsDate() then R += 'Date,';
        if V.IsDateFormula() then R += 'DateFormula,';
        if V.IsDateTime() then R += 'DateTime,';
        if V.IsDecimal() then R += 'Decimal,';
        if V.IsDefaultLayout() then R += 'DefaultLayout,';
        if V.IsDictionary() then R += 'Dictionary,';
        if V.IsDotNet() then R += 'DotNet,';
        if V.IsDuration() then R += 'Duration,';
        if V.IsExecutionMode() then R += 'ExecutionMode,';
        if V.IsFieldRef() then R += 'FieldRef,';
        if V.IsFile() then R += 'File,';
        if V.IsFilterPageBuilder() then R += 'FilterPageBuilder,';
        if V.IsGuid() then R += 'Guid,';
        if V.IsInStream() then R += 'InStream,';
        if V.IsInteger() then R += 'Integer,';
        if V.IsJsonArray() then R += 'JsonArray,';
        if V.IsJsonObject() then R += 'JsonObject,';
        if V.IsJsonToken() then R += 'JsonToken,';
        if V.IsJsonValue() then R += 'JsonValue,';
        if V.IsList() then R += 'List,';
        if V.IsNotification() then R += 'Notification,';
        if V.IsObjectType() then R += 'ObjectType,';
        if V.IsOption() then R += 'Option,';
        if V.IsOutStream() then R += 'OutStream,';
        if V.IsPromptMode() then R += 'PromptMode,';
        if V.IsRecord() then R += 'Record,';
        if V.IsRecordId() then R += 'RecordId,';
        if V.IsRecordRef() then R += 'RecordRef,';
        if V.IsReportFormat() then R += 'ReportFormat,';
        if V.IsSecurityFiltering() then R += 'SecurityFiltering,';
        if V.IsTableConnectionType() then R += 'TableConnectionType,';
        if V.IsTestPermissions() then R += 'TestPermissions,';
        if V.IsText() then R += 'Text,';
        if V.IsTextBuilder() then R += 'TextBuilder,';
        if V.IsTextConstant() then R += 'TextConstant,';
        if V.IsTextEncoding() then R += 'TextEncoding,';
        if V.IsTime() then R += 'Time,';
        if V.IsTransactionType() then R += 'TransactionType,';
        if V.IsWideChar() then R += 'WideChar,';
        if V.IsXmlAttribute() then R += 'XmlAttribute,';
        if V.IsXmlAttributeCollection() then R += 'XmlAttributeCollection,';
        if V.IsXmlCData() then R += 'XmlCData,';
        if V.IsXmlComment() then R += 'XmlComment,';
        if V.IsXmlDeclaration() then R += 'XmlDeclaration,';
        if V.IsXmlDocument() then R += 'XmlDocument,';
        if V.IsXmlDocumentType() then R += 'XmlDocumentType,';
        if V.IsXmlElement() then R += 'XmlElement,';
        if V.IsXmlNamespaceManager() then R += 'XmlNamespaceManager,';
        if V.IsXmlNameTable() then R += 'XmlNameTable,';
        if V.IsXmlNode() then R += 'XmlNode,';
        if V.IsXmlNodeList() then R += 'XmlNodeList,';
        if V.IsXmlProcessingInstruction() then R += 'XmlProcessingInstruction,';
        if V.IsXmlReadOptions() then R += 'XmlReadOptions,';
        if V.IsXmlText() then R += 'XmlText,';
        if V.IsXmlWriteOptions() then R += 'XmlWriteOptions,';
    end;

    local procedure KindOfText(P: Text): Text
    begin
        exit(Kind(P));
    end;

    local procedure KindOfCode(P: Code[30]): Text
    begin
        exit(Kind(P));
    end;

    local procedure Forward(P: Variant): Text
    begin
        exit(Kind(P));
    end;

    local procedure Two(P: Variant; Q: Text): Text
    begin
        exit(Kind(P) + Kind(Q));
    end;

    local procedure ReturnLbl(): Variant
    begin
        exit(GlobalLbl);
    end;

    local procedure ReturnText(): Text
    begin
        exit(GlobalLbl);
    end;

    local procedure Fill(var V: Variant)
    begin
        V := GlobalLbl;
    end;
}

codeunit 83456 "BV2 Label Log"
{
    SingleInstance = true;

    var
        Seen: Text;

    procedure Set(T: Text)
    begin
        Seen := T;
    end;

    procedure Get(): Text
    begin
        exit(Seen);
    end;
}

codeunit 83457 "BV2 Label Source"
{
    var
        OwnLbl: Label 'own label';

    procedure GetVariant(): Variant
    begin
        exit(OwnLbl);
    end;

    procedure RaiseVariant(P: Variant)
    begin
        OnVariant(P);
    end;

    procedure RaiseOwn()
    begin
        OnVariant(OwnLbl);
    end;

    procedure RaiseText(P: Text)
    begin
        OnText(P);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnVariant(P: Variant)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnText(P: Text)
    begin
    end;
}

codeunit 83458 "BV2 Label Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BV2 Label Source", 'OnVariant', '', false, false)]
    local procedure HandleVariant(P: Variant)
    var
        Log: Codeunit "BV2 Label Log";
    begin
        Log.Set(Kind(P));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BV2 Label Source", 'OnText', '', false, false)]
    local procedure HandleText(P: Text)
    var
        Log: Codeunit "BV2 Label Log";
    begin
        Log.Set(Kind(P));
    end;

    local procedure Kind(V: Variant) R: Text
    begin
        if V.IsAction() then R += 'Action,';
        if V.IsAutomation() then R += 'Automation,';
        if V.IsBigInteger() then R += 'BigInteger,';
        if V.IsBinary() then R += 'Binary,';
        if V.IsBoolean() then R += 'Boolean,';
        if V.IsByte() then R += 'Byte,';
        if V.IsChar() then R += 'Char,';
        if V.IsClientType() then R += 'ClientType,';
        if V.IsCode() then R += 'Code,';
        if V.IsCodeunit() then R += 'Codeunit,';
        if V.IsDataClassification() then R += 'DataClassification,';
        if V.IsDataClassificationType() then R += 'DataClassificationType,';
        if V.IsDate() then R += 'Date,';
        if V.IsDateFormula() then R += 'DateFormula,';
        if V.IsDateTime() then R += 'DateTime,';
        if V.IsDecimal() then R += 'Decimal,';
        if V.IsDefaultLayout() then R += 'DefaultLayout,';
        if V.IsDictionary() then R += 'Dictionary,';
        if V.IsDotNet() then R += 'DotNet,';
        if V.IsDuration() then R += 'Duration,';
        if V.IsExecutionMode() then R += 'ExecutionMode,';
        if V.IsFieldRef() then R += 'FieldRef,';
        if V.IsFile() then R += 'File,';
        if V.IsFilterPageBuilder() then R += 'FilterPageBuilder,';
        if V.IsGuid() then R += 'Guid,';
        if V.IsInStream() then R += 'InStream,';
        if V.IsInteger() then R += 'Integer,';
        if V.IsJsonArray() then R += 'JsonArray,';
        if V.IsJsonObject() then R += 'JsonObject,';
        if V.IsJsonToken() then R += 'JsonToken,';
        if V.IsJsonValue() then R += 'JsonValue,';
        if V.IsList() then R += 'List,';
        if V.IsNotification() then R += 'Notification,';
        if V.IsObjectType() then R += 'ObjectType,';
        if V.IsOption() then R += 'Option,';
        if V.IsOutStream() then R += 'OutStream,';
        if V.IsPromptMode() then R += 'PromptMode,';
        if V.IsRecord() then R += 'Record,';
        if V.IsRecordId() then R += 'RecordId,';
        if V.IsRecordRef() then R += 'RecordRef,';
        if V.IsReportFormat() then R += 'ReportFormat,';
        if V.IsSecurityFiltering() then R += 'SecurityFiltering,';
        if V.IsTableConnectionType() then R += 'TableConnectionType,';
        if V.IsTestPermissions() then R += 'TestPermissions,';
        if V.IsText() then R += 'Text,';
        if V.IsTextBuilder() then R += 'TextBuilder,';
        if V.IsTextConstant() then R += 'TextConstant,';
        if V.IsTextEncoding() then R += 'TextEncoding,';
        if V.IsTime() then R += 'Time,';
        if V.IsTransactionType() then R += 'TransactionType,';
        if V.IsWideChar() then R += 'WideChar,';
        if V.IsXmlAttribute() then R += 'XmlAttribute,';
        if V.IsXmlAttributeCollection() then R += 'XmlAttributeCollection,';
        if V.IsXmlCData() then R += 'XmlCData,';
        if V.IsXmlComment() then R += 'XmlComment,';
        if V.IsXmlDeclaration() then R += 'XmlDeclaration,';
        if V.IsXmlDocument() then R += 'XmlDocument,';
        if V.IsXmlDocumentType() then R += 'XmlDocumentType,';
        if V.IsXmlElement() then R += 'XmlElement,';
        if V.IsXmlNamespaceManager() then R += 'XmlNamespaceManager,';
        if V.IsXmlNameTable() then R += 'XmlNameTable,';
        if V.IsXmlNode() then R += 'XmlNode,';
        if V.IsXmlNodeList() then R += 'XmlNodeList,';
        if V.IsXmlProcessingInstruction() then R += 'XmlProcessingInstruction,';
        if V.IsXmlReadOptions() then R += 'XmlReadOptions,';
        if V.IsXmlText() then R += 'XmlText,';
        if V.IsXmlWriteOptions() then R += 'XmlWriteOptions,';
    end;
}
