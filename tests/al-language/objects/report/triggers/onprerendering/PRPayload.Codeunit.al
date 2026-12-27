// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PRPayloadFixtures.al, Probe Observer
// Facts: which OnPreRendering triggers of a report and its reportextensions run, what payload each one sees, and which
// payloads BC rejects. Every literal was observed on a local BC 28.5 service tier.
codeunit 69315 "PR Payload Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PR Payload Log";
        RejectedTxt: Label 'Unable to deserialize report rendering payload.', Locked = true;
        RejectedCodeTxt: Label 'ReportRendering:Json', Locked = true;

    [Test]
    procedure SaveAsXml_ReportAndTwoExtensions_RunBaseThenByObjectId()
    begin
        Accepted(0, 'base pre;base render [];extA [];extB [];base post;');
    end;

    [Test]
    procedure SaveAsXml_VersionText_IsAccepted()
    begin
        Accepted(4, 'base pre;base render [];extA [];extB [version,];base post;');
    end;

    [Test]
    procedure SaveAsXml_OtherVersionText_IsAccepted()
    begin
        Accepted(5, 'base pre;base render [];extA [];extB [version,];base post;');
    end;

    [Test]
    procedure SaveAsXml_SaveFormatInteger_IsAccepted()
    begin
        Accepted(6, 'base pre;base render [];extA [];extB [saveformat,];base post;');
    end;

    [Test]
    procedure SaveAsXml_PrimaryDocumentText_IsAccepted()
    begin
        Accepted(7, 'base pre;base render [];extA [];extB [primaryDocument,];base post;');
    end;

    [Test]
    procedure SaveAsXml_AttachmentsEmptyArray_IsAccepted()
    begin
        Accepted(8, 'base pre;base render [];extA [];extB [attachments,];base post;');
    end;

    [Test]
    procedure SaveAsXml_AdditionalDocumentsEmptyArray_IsAccepted()
    begin
        Accepted(9, 'base pre;base render [];extA [];extB [additionalDocuments,];base post;');
    end;

    [Test]
    procedure SaveAsXml_AdditionalDocumentsTextArray_IsAccepted()
    begin
        Accepted(10, 'base pre;base render [];extA [];extB [additionalDocuments,];base post;');
    end;

    [Test]
    procedure SaveAsXml_AdditionalDocumentsNull_IsAccepted()
    begin
        Accepted(11, 'base pre;base render [];extA [];extB [additionalDocuments,];base post;');
    end;

    [Test]
    procedure SaveAsXml_ProtectionEmptyObject_IsAccepted()
    begin
        Accepted(12, 'base pre;base render [];extA [];extB [protection,];base post;');
    end;

    [Test]
    procedure SaveAsXml_ProtectionUserAndAdmin_IsAccepted()
    begin
        Accepted(13, 'base pre;base render [];extA [];extB [protection,];base post;');
    end;

    [Test]
    procedure SaveAsXml_TwoKnownMembers_IsAccepted()
    begin
        Accepted(14, 'base pre;base render [];extA [];extB [version,additionalDocuments,];base post;');
    end;

    [Test]
    procedure SaveAsXml_UnknownMember_IsRejected()
    begin
        Rejected(20, 'base pre;base render [];extA [];extB [Foo,];');
    end;

    [Test]
    procedure SaveAsXml_UnknownMemberByCase_IsRejected()
    begin
        Rejected(21, 'base pre;base render [];extA [];extB [foo,];');
    end;

    [Test]
    procedure SaveAsXml_VersionByCase_IsRejected()
    begin
        Rejected(22, 'base pre;base render [];extA [];extB [Version,];');
    end;

    [Test]
    procedure SaveAsXml_SaveFormatByCase_IsRejected()
    begin
        Rejected(23, 'base pre;base render [];extA [];extB [saveFormat,];');
    end;

    [Test]
    procedure SaveAsXml_AttachmentSingular_IsRejected()
    begin
        Rejected(24, 'base pre;base render [];extA [];extB [attachment,];');
    end;

    [Test]
    procedure SaveAsXml_NestedNameAtTop_IsRejected()
    begin
        Rejected(25, 'base pre;base render [];extA [];extB [relationship,];');
    end;

    [Test]
    procedure SaveAsXml_KnownPlusUnknownMember_IsRejected()
    begin
        Rejected(26, 'base pre;base render [];extA [];extB [version,Foo,];');
    end;

    [Test]
    procedure SaveAsXml_VersionInteger_IsRejected()
    begin
        Rejected(27, 'base pre;base render [];extA [];extB [version,];');
    end;

    [Test]
    procedure SaveAsXml_SaveFormatPdfText_IsRejected()
    begin
        Rejected(28, 'base pre;base render [];extA [];extB [saveformat,];');
    end;

    [Test]
    procedure SaveAsXml_SaveFormatOtherText_IsRejected()
    begin
        Rejected(29, 'base pre;base render [];extA [];extB [saveformat,];');
    end;

    [Test]
    procedure SaveAsXml_PrimaryDocumentInteger_IsRejected()
    begin
        Rejected(30, 'base pre;base render [];extA [];extB [primaryDocument,];');
    end;

    [Test]
    procedure SaveAsXml_AttachmentsText_IsRejected()
    begin
        Rejected(31, 'base pre;base render [];extA [];extB [attachments,];');
    end;

    [Test]
    procedure SaveAsXml_AttachmentsTextArray_IsRejected()
    begin
        Rejected(32, 'base pre;base render [];extA [];extB [attachments,];');
    end;

    [Test]
    procedure SaveAsXml_AdditionalDocumentsText_IsRejected()
    begin
        Rejected(33, 'base pre;base render [];extA [];extB [additionalDocuments,];');
    end;

    [Test]
    procedure SaveAsXml_AdditionalDocumentsIntegerArray_IsRejected()
    begin
        Rejected(34, 'base pre;base render [];extA [];extB [additionalDocuments,];');
    end;

    [Test]
    procedure SaveAsXml_ProtectionText_IsRejected()
    begin
        Rejected(35, 'base pre;base render [];extA [];extB [protection,];');
    end;

    [Test]
    procedure SaveAsXml_ProtectionUnknownInner_IsRejected()
    begin
        Rejected(36, 'base pre;base render [];extA [];extB [protection,];');
    end;

    [Test]
    procedure SaveAsXml_ReadFromUnknownMember_IsRejected()
    begin
        Rejected(37, 'base pre;base render [];extA [];extB [Foo,];');
    end;

    [Test]
    procedure SaveAsXml_UnknownMemberOfTheReport_IsRejected()
    begin
        Rejected(40, 'base pre;base render [];extA [Foo,];extB [Foo,];');
    end;

    [Test]
    procedure SaveAsXml_MemberAddedByReportRemovedByExtension_IsAccepted()
    begin
        Accepted(41, 'base pre;base render [];extA [Foo,];extB [];base post;');
    end;

    [Test]
    procedure SaveAsXml_MemberAddedAndRemovedByExtensions_IsAccepted()
    begin
        Accepted(42, 'base pre;base render [];extA [];extB [Foo,];base post;');
    end;

    [Test]
    procedure SaveAsXml_PayloadClearedByExtension_IsEmptyForTheNext()
    begin
        Accepted(43, 'base pre;base render [];extA [Foo,];extB [];base post;');
    end;

    [Test]
    procedure SaveAsXml_ErrorInExtensionTrigger_Surfaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Init(44);
        asserterror SaveXml();
        Observer.ObserveError('save');
        Observer.Observe('log', Log.Take());
        Observer.Expect('save|text', 'ext boom');
        Observer.Expect('save|code', 'Dialog');
        Observer.Expect('log', 'base pre;base render [];extA [];');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_ErrorInReportTrigger_Surfaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Init(45);
        asserterror SaveXml();
        Observer.ObserveError('save');
        Observer.Observe('log', Log.Take());
        Observer.Expect('save|text', 'base boom');
        Observer.Expect('save|code', 'Dialog');
        Observer.Expect('log', 'base pre;base render [];');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAsXml_RejectedPayloadWithUsedResult_ReturnsFalse()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Result: Boolean;
    begin
        Log.Init(40);
        TempBlob.CreateOutStream(OutStr);
        ClearLastError();
        Result := Report.SaveAs(Report::"PR Payload Base", '', ReportFormat::Xml, OutStr);
        Observer.Observe('result', Format(Result, 0, 9));
        Observer.ObserveError('save');
        Observer.Observe('length', Format(TempBlob.Length(), 0, 9));
        Observer.Observe('log', Log.Take());
        Observer.Expect('result', 'false');
        Observer.Expect('save|text', RejectedTxt);
        Observer.Expect('save|code', RejectedCodeTxt);
        Observer.Expect('length', '0');
        Observer.Expect('log', 'base pre;base render [];extA [Foo,];extB [Foo,];');
        Observer.Verify();
    end;

    [Test]
    procedure Run_ProcessingOnlyReportWithUnknownMember_IsRejected()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Init(0);
        asserterror Report.Run(Report::"PR Payload Proc");
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Expect('run|text', RejectedTxt);
        Observer.Expect('run|code', RejectedCodeTxt);
        Observer.Expect('log', 'proc pre;proc render;');
        Observer.Verify();
    end;

    local procedure SaveXml()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"PR Payload Base", '', ReportFormat::Xml, OutStr);
    end;

    local procedure Accepted(Mode: Integer; ExpectedLog: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Init(Mode);
        SaveXml();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', ExpectedLog);
        Observer.Verify();
    end;

    local procedure Rejected(Mode: Integer; ExpectedLog: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Init(Mode);
        asserterror SaveXml();
        Observer.ObserveError('save');
        Observer.Observe('log', Log.Take());
        Observer.Expect('save|text', RejectedTxt);
        Observer.Expect('save|code', RejectedCodeTxt);
        Observer.Expect('log', ExpectedLog);
        Observer.Verify();
    end;
}
