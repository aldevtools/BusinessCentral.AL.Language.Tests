// Fixtures used: the objects of this file, Probe Observer (codeunit 69160), Base Application report 99001048.
// Base Application holds report 99001048 and reportextension 99001048, which places a data item after "Transfer Line". This app
// depends on it and extends the same report with a lower object id. Neither extension names a data item of the other.
codeunit 88067 "RLI Trace"
{
    SingleInstance = true;
    var Events: Text;
    procedure Push(Value: Text) begin Events += Value + ';'; end;
    procedure Take() Result: Text begin Result := Events; Events := ''; end;
}

reportextension 88068 "RLI Base Item" extends "Planning Availability"
{
    dataset
    {
        add(TopLevel) { column(RliTopNumber; Number + 41) { } }
        modify(TopLevel)
        {
            trigger OnBeforePreDataItem() begin Trace.Push('BeforePre'); end;
            trigger OnAfterPreDataItem() begin Trace.Push('AfterPre'); end;
            trigger OnBeforeAfterGetRecord() begin Trace.Push('BeforeAGR'); end;
            trigger OnAfterAfterGetRecord() begin Trace.Push('AfterAGR'); end;
            trigger OnBeforePostDataItem() begin Trace.Push('BeforePost'); end;
            trigger OnAfterPostDataItem() begin Trace.Push('AfterPost'); end;
        }
    }
    var Trace: Codeunit "RLI Trace";
}

codeunit 88069 "RLI Lower Id Tests"
{
    // local object: the report extension of this file and its trace.
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LowerIdInTheDependentApp_NoItemInCommon_SaveAsXml()
    var
        ProdOrderLine: Record "Prod. Order Line";
        Trace: Codeunit "RLI Trace";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Input: InStream;
        Output: OutStream;
        Line: Text;
        Xml: Text;
        Saved: Boolean;
    begin
        // The added data item of extension 99001048 runs too: one line of a released order, due on a date no other row has.
        ProdOrderLine.Init();
        ProdOrderLine.Status := ProdOrderLine.Status::Released;
        ProdOrderLine."Prod. Order No." := 'RLI1';
        ProdOrderLine."Line No." := 10000;
        ProdOrderLine."Item No." := 'RLIITEM';
        ProdOrderLine."Due Date" := DMY2Date(17, 3, 2031);
        ProdOrderLine."Remaining Qty. (Base)" := 7;
        ProdOrderLine.Insert();
        Trace.Take();
        TempBlob.CreateOutStream(Output, TextEncoding::UTF8);
        Saved := Report.SaveAs(Report::"Planning Availability", '', ReportFormat::Xml, Output);
        Observer.Observe('saved', Format(Saved));
        if not Saved then
            Observer.ObserveError('save');
        Observer.Observe('trace', Trace.Take());
        TempBlob.CreateInStream(Input, TextEncoding::UTF8);
        while not Input.EOS() do begin
            Input.ReadText(Line);
            Xml += Line;
        end;
        Observer.Observe('column', Format(Xml.Contains('<Column name="RliTopNumber">42</Column>')));
        Observer.Observe('columns', Format(Occurrences(Xml, 'name="RliTopNumber"')));
        Observer.Observe('added item', Format(Xml.Contains('name="PlanningBuffItemNo">RLIITEM</Column>')));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('trace', 'BeforePre;AfterPre;BeforeAGR;AfterAGR;BeforePost;AfterPost;');
        Observer.Expect('column', 'Yes');
        Observer.Expect('columns', '1');
        Observer.Expect('added item', 'Yes');
        Observer.Verify();
    end;

    local procedure Occurrences(Xml: Text; Part: Text): Integer
    begin
        exit((StrLen(Xml) - StrLen(Xml.Replace(Part, ''))) div StrLen(Part));
    end;
}
