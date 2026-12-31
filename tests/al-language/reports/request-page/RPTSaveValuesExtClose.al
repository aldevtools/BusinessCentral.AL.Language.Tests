// A report extension adds request page fields to a report with SaveValues = true. Claims, the same for base and extension fields:
//   a close by OK (processing-only report) or by SaveAsXml stores the values; a handler that raises an error, ends without an action, or cancels stores nothing;
//   a procedure of the report or of the extension, called on the report variable before the run, wins over the stored value, on the request page and in the
//   triggers (RunModal, and SaveAs on the variable); a RunModal that ends with OK or SaveAsXml then stores the caller's value, SaveAs on the variable does not;
//   a processing-only report cannot SaveAs, and only its request page has OK.
// Fixtures used: the objects of RPTSaveValuesExtFixtures.al (87770 to 87781), Probe Observer (codeunit 69160), Temp Blob (System Application).
codeunit 87779 "RPT SVX Close Tests"
{
    // local object: each test commits, and runs the reports of this topic.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVX Log";
        CloseBy: Option OK,Cancel,NoAction,Raise,SaveAsXml;
        DoSet: Boolean;
        SetText: Text[30];
        SetBaseText: Text[30];
        SetFlag: Boolean;
        SetInt: Integer;
        ShapeName: Text;

    // ---------------------------------------------------------------- how the request page is closed

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_HandlerError_AssertError()
    begin
        CloseSeed();
        Prepare(CloseBy::Raise, true, 'new', 'bnew', false, 2, 'shape');
        asserterror Report.RunModal(Report::"RPT SVX Close");
        Obs.ObserveError('shape error');
        Obs.Observe('shape log', Log.Take());
        CloseRead('next');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold text=old int=1');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext OnPreReport text=old int=1;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_HandlerError_TryFunction()
    begin
        CloseSeed();
        Prepare(CloseBy::Raise, true, 'new', 'bnew', false, 2, 'shape');
        Outcome(TryRunClose());
        Obs.Observe('shape log', Log.Take());
        CloseRead('next');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold text=old int=1');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext OnPreReport text=old int=1;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_NoAction()
    begin
        CloseSeed();
        Prepare(CloseBy::NoAction, true, 'new', 'bnew', false, 2, 'shape');
        Outcome(TryRunClose());
        Obs.Observe('shape log', Log.Take());
        CloseRead('next');
        Obs.Expect('shape RunModal', 'returned');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold text=old int=1');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext OnPreReport text=old int=1;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_Cancel()
    begin
        CloseSeed();
        Prepare(CloseBy::Cancel, true, 'new', 'bnew', false, 2, 'shape');
        Outcome(TryRunClose());
        Obs.Observe('shape log', Log.Take());
        CloseRead('next');
        Obs.Expect('shape RunModal', 'returned');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=bold text=old int=1');
        Obs.Expect('next log', 'base OnPreReport text=bold;ext OnPreReport text=old int=1;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Close_SaveAsXml()
    begin
        DataStoreBySaveAsXml('old', 'bold', false);
        Prepare(CloseBy::SaveAsXml, true, 'new', 'bnew', true, 0, 'shape');
        DataRunModal();
        Prepare(CloseBy::SaveAsXml, false, '', '', false, 0, 'next');
        DataRunModal();
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'third');
        DataRunModal();
        Obs.Expect('store log', 'base OnPreReport text=bold flag=false;ext OnPreReport text=old flag=false;');
        Obs.Expect('shape log', 'base OnPreReport text=bnew flag=true;ext OnPreReport text=new flag=true;');
        Obs.Expect('next shown', 'base=bnew baseflag=Yes text=new flag=Yes');
        Obs.Expect('next log', 'base OnPreReport text=bnew flag=true;ext OnPreReport text=new flag=true;');
        Obs.Expect('third shown', 'base=bnew baseflag=Yes text=new flag=Yes');
        Obs.Expect('third log', '');
        Obs.Verify();
    end;

    // ---------------------------------------------------------------- a procedure called on the report variable before the run

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Caller_RunModal_AfterOk()
    begin
        CallerSeed('stored', 'bstored', true);
        CallerRunModal('caller', 'bcaller', false);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('caller shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('caller log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Expect('later shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Caller_RunModal_AfterOk_FlagTrueOverFalse()
    begin
        CallerSeed('stored', 'bstored', false);
        CallerRunModal('', '', true);
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=false;ext OnPreReport text=stored flag=false;');
        Obs.Expect('caller shown', 'base= baseflag=Yes text= flag=Yes');
        Obs.Expect('caller log', 'base OnPreReport text= flag=true;ext OnPreReport text= flag=true;');
        Obs.Expect('later shown', 'base= baseflag=Yes text= flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Caller_SaveAs_AfterOk()
    var
        Rep: Report "RPT SVX Caller";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        CallerSeed('stored', 'bstored', true);
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'save');
        TempBlob.CreateOutStream(OutStr);
        Rep.SetBase('bcaller', false);
        Rep.SetExt('caller', false);
        Obs.Observe('SaveAs', Format(Rep.SaveAs('', ReportFormat::Xml, OutStr), 0, 9));
        Obs.ObserveError('SaveAs error');
        Obs.Observe('SaveAs log', Log.Take());
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        Report.RunModal(Report::"RPT SVX Caller");
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('SaveAs', 'false');
        Obs.Expect('SaveAs error|text', 'Report 87780 is a processing-only report. Output cannot be rendered and saved to a file.');
        Obs.Expect('SaveAs error|code', 'ReportProcessingOnly');
        Obs.Expect('SaveAs log', '');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Caller_RunModal_AfterSaveAsXml()
    begin
        DataStoreBySaveAsXml('stored', 'bstored', true);
        DataRunModalCaller('caller', 'bcaller', false);
        Obs.Expect('store log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('caller shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('caller log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Expect('later shown', 'base=bcaller baseflag=No text=caller flag=No');
        Obs.Expect('later log', '');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Caller_RunModal_AfterSaveAsXml_FlagTrueOverFalse()
    begin
        DataStoreBySaveAsXml('stored', 'bstored', false);
        DataRunModalCaller('', '', true);
        Obs.Expect('store log', 'base OnPreReport text=bstored flag=false;ext OnPreReport text=stored flag=false;');
        Obs.Expect('caller shown', 'base= baseflag=Yes text= flag=Yes');
        Obs.Expect('caller log', 'base OnPreReport text= flag=true;ext OnPreReport text= flag=true;');
        Obs.Expect('later shown', 'base= baseflag=Yes text= flag=Yes');
        Obs.Expect('later log', '');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Caller_SaveAs_AfterSaveAsXml()
    begin
        DataStoreBySaveAsXml('stored', 'bstored', true);
        DataSaveAs(false, 'no call');
        DataSaveAs(true, 'caller');
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        DataRunModal();
        Obs.Expect('store log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('no call SaveAs', 'true');
        Obs.Expect('no call log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('no call dataset', 'BaseTextCol=bstored;BaseFlagCol=True;ExtTextCol=stored;ExtFlagCol=True;');
        Obs.Expect('caller SaveAs', 'true');
        Obs.Expect('caller log', 'base OnPreReport text=bcaller flag=false;ext OnPreReport text=caller flag=false;');
        Obs.Expect('caller dataset', 'BaseTextCol=bcaller;BaseFlagCol=False;ExtTextCol=caller;ExtFlagCol=False;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('later log', '');
        Obs.Verify();
    end;

    // ---------------------------------------------------------------- a procedure whose write is in a branch that is not taken

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Caller_BranchNotTaken_Nothing()
    var
        Rep: Report "RPT SVX Caller";
    begin
        CallerSeed('stored', 'bstored', true);
        Prepare(CloseBy::OK, false, '', '', false, 0, 'caller');
        Rep.SetExtWhen('', false);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        Report.RunModal(Report::"RPT SVX Caller");
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('caller shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Expect('caller log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Caller_BranchNotTaken_TextOnly()
    var
        Rep: Report "RPT SVX Caller";
    begin
        CallerSeed('stored', 'bstored', true);
        Prepare(CloseBy::OK, false, '', '', false, 0, 'caller');
        Rep.SetExtWhen('caller', false);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        Report.RunModal(Report::"RPT SVX Caller");
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('caller shown', 'base=bstored baseflag=Yes text=caller flag=Yes');
        Obs.Expect('caller log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=caller flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=Yes text=caller flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CallerHandler')]
    procedure Caller_BranchNotTaken_FlagOnly()
    var
        Rep: Report "RPT SVX Caller";
    begin
        CallerSeed('stored', 'bstored', false);
        Prepare(CloseBy::OK, false, '', '', false, 0, 'caller');
        Rep.SetExtWhen('', true);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        Report.RunModal(Report::"RPT SVX Caller");
        Obs.Expect('seed log', 'base OnPreReport text=bstored flag=false;ext OnPreReport text=stored flag=false;');
        Obs.Expect('caller shown', 'base=bstored baseflag=No text=stored flag=Yes');
        Obs.Expect('caller log', 'base OnPreReport text=bstored flag=false;ext OnPreReport text=stored flag=true;');
        Obs.Expect('later shown', 'base=bstored baseflag=No text=stored flag=Yes');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('DataHandler')]
    procedure Caller_SaveAs_BranchNotTaken()
    var
        Rep: Report "RPT SVX Data";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        DataStoreBySaveAsXml('stored', 'bstored', true);
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'caller');
        Rep.SetExtWhen('', false);
        TempBlob.CreateOutStream(OutStr);
        Obs.Observe('caller SaveAs', Format(Rep.SaveAs('', ReportFormat::Xml, OutStr), 0, 9));
        Obs.Observe('caller log', Log.Take());
        Obs.Expect('store log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Expect('caller SaveAs', 'true');
        Obs.Expect('caller log', 'base OnPreReport text=bstored flag=true;ext OnPreReport text=stored flag=true;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_OK()
    begin
        CloseSeed();
        Prepare(CloseBy::OK, true, 'new', 'bnew', false, 2, 'shape');
        Report.RunModal(Report::"RPT SVX Close");
        Obs.Observe('shape log', Log.Take());
        CloseRead('next');
        Obs.Expect('shape log', 'base OnPreReport text=bnew;ext OnPreReport text=new int=2;');
        Obs.Expect('next shown', 'base=bnew text=new int=2');
        Obs.Expect('next log', 'base OnPreReport text=bnew;ext OnPreReport text=new int=2;');
        Obs.Verify();
    end;

    local procedure CallerSeed(NewText: Text[30]; NewBaseText: Text[30]; NewFlag: Boolean)
    begin
        Prepare(CloseBy::OK, true, NewText, NewBaseText, NewFlag, 0, 'seed');
        Report.RunModal(Report::"RPT SVX Caller");
        Obs.Observe('seed log', Log.Take());
    end;

    local procedure CallerRunModal(CallerText: Text[30]; CallerBaseText: Text[30]; CallerFlag: Boolean)
    var
        Rep: Report "RPT SVX Caller";
    begin
        Prepare(CloseBy::OK, false, '', '', false, 0, 'caller');
        Rep.SetBase(CallerBaseText, CallerFlag);
        Rep.SetExt(CallerText, CallerFlag);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        Report.RunModal(Report::"RPT SVX Caller");
    end;

    local procedure Prepare(NewClose: Option OK,Cancel,NoAction,Raise,SaveAsXml; NewDoSet: Boolean; NewText: Text[30]; NewBaseText: Text[30]; NewFlag: Boolean; NewInt: Integer; NewShapeName: Text)
    begin
        Commit();
        ClearLastError();
        Log.Take();
        CloseBy := NewClose;
        DoSet := NewDoSet;
        SetText := NewText;
        SetBaseText := NewBaseText;
        SetFlag := NewFlag;
        SetInt := NewInt;
        ShapeName := NewShapeName;
    end;

    local procedure Outcome(Ok: Boolean)
    begin
        if Ok then
            Obs.Observe(ShapeName + ' RunModal', 'returned')
        else
            Obs.ObserveError(ShapeName + ' error');
    end;

    local procedure CloseSeed()
    begin
        Prepare(CloseBy::OK, true, 'old', 'bold', false, 1, 'seed');
        Report.RunModal(Report::"RPT SVX Close");
    end;

    local procedure CloseRead(NewShapeName: Text)
    begin
        Prepare(CloseBy::OK, false, '', '', false, 0, NewShapeName);
        Report.RunModal(Report::"RPT SVX Close");
        Obs.Observe(NewShapeName + ' log', Log.Take());
    end;

    [TryFunction]
    local procedure TryRunClose()
    begin
        Report.RunModal(Report::"RPT SVX Close");
    end;

    // The stored values the cells of report 87776 start from, written by a run that ends with SaveAsXml (its request page has no OK).
    local procedure DataStoreBySaveAsXml(NewText: Text[30]; NewBaseText: Text[30]; NewFlag: Boolean)
    begin
        Prepare(CloseBy::SaveAsXml, true, NewText, NewBaseText, NewFlag, 0, 'store');
        DataRunModal();
    end;

    local procedure DataRunModal()
    var
        Rep: Report "RPT SVX Data";
    begin
        Rep.RunModal();
        Obs.Observe(ShapeName + ' log', Log.Take());
    end;

    local procedure DataRunModalCaller(CallerText: Text[30]; CallerBaseText: Text[30]; CallerFlag: Boolean)
    var
        Rep: Report "RPT SVX Data";
    begin
        Prepare(CloseBy::SaveAsXml, false, '', '', false, 0, 'caller');
        Rep.SetBase(CallerBaseText, CallerFlag);
        Rep.SetExt(CallerText, CallerFlag);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Prepare(CloseBy::Cancel, false, '', '', false, 0, 'later');
        DataRunModal();
    end;

    local procedure DataSaveAs(CallProcedures: Boolean; NewShapeName: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Rep: Report "RPT SVX Data";
        OutStr: OutStream;
        InStr: InStream;
        Xml: XmlDocument;
    begin
        Prepare(CloseBy::Cancel, false, '', '', false, 0, NewShapeName);
        if CallProcedures then begin
            Rep.SetBase('bcaller', false);
            Rep.SetExt('caller', false);
        end;
        TempBlob.CreateOutStream(OutStr);
        Obs.Observe(NewShapeName + ' SaveAs', Format(Rep.SaveAs('', ReportFormat::Xml, OutStr), 0, 9));
        Obs.Observe(NewShapeName + ' log', Log.Take());
        TempBlob.CreateInStream(InStr);
        if XmlDocument.ReadFrom(InStr, Xml) then
            Obs.Observe(NewShapeName + ' dataset', Columns(Xml));
    end;

    local procedure Columns(Xml: XmlDocument) Result: Text
    var
        Nodes: XmlNodeList;
        Node: XmlNode;
        Attr: XmlAttribute;
    begin
        Xml.SelectNodes('//Column', Nodes);
        foreach Node in Nodes do
            if Node.AsXmlElement().Attributes().Get('name', Attr) then
                Result += Attr.Value() + '=' + Node.AsXmlElement().InnerText() + ';';
    end;

    [RequestPageHandler]
    procedure CloseHandler(var RP: TestRequestPage "RPT SVX Close")
    begin
        if DoSet then begin
            RP.BaseText.SetValue(SetBaseText);
            RP.ExtText.SetValue(SetText);
            RP.ExtInt.SetValue(SetInt);
        end else
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' text=' + RP.ExtText.Value() + ' int=' + RP.ExtInt.Value());
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Cancel:
                RP.Cancel().Invoke();
            CloseBy::Raise:
                Error('handler stops');
        end;
    end;

    [RequestPageHandler]
    procedure DataHandler(var RP: TestRequestPage "RPT SVX Data")
    begin
        if DoSet then begin
            RP.BaseText.SetValue(SetBaseText);
            RP.BaseFlag.SetValue(SetFlag);
            RP.ExtText.SetValue(SetText);
            RP.ExtFlag.SetValue(SetFlag);
        end else
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' baseflag=' + RP.BaseFlag.Value() + ' text=' + RP.ExtText.Value() + ' flag=' + RP.ExtFlag.Value());
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Cancel:
                RP.Cancel().Invoke();
            CloseBy::SaveAsXml:
                RP.SaveAsXml(ShapeName + '-params.xml', ShapeName + '-data.xml');
        end;
    end;

    [RequestPageHandler]
    procedure CallerHandler(var RP: TestRequestPage "RPT SVX Caller")
    begin
        if DoSet then begin
            RP.BaseText.SetValue(SetBaseText);
            RP.BaseFlag.SetValue(SetFlag);
            RP.ExtText.SetValue(SetText);
            RP.ExtFlag.SetValue(SetFlag);
        end else
            Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseText.Value() + ' baseflag=' + RP.BaseFlag.Value() + ' text=' + RP.ExtText.Value() + ' flag=' + RP.ExtFlag.Value());
        case CloseBy of
            CloseBy::OK:
                RP.OK().Invoke();
            CloseBy::Cancel:
                RP.Cancel().Invoke();
        end;
    end;
}
