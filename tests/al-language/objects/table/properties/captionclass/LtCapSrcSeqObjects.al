// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own table 97704, pages 97710 and 97711, table, page and report extension 97700
// Table, pages and Base Application extensions of the caption reading tests
// local object: the CaptionClass of each field, the control captions and the Labels are what the tests check.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

table 97704 "LT CapSrc Seq"
{
    Caption = 'CapSrc Seq';

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'CapSrc Seq No'; }
        field(10; SA; Code[20]) { Caption = 'SA cap'; CaptionClass = 'LTCSS,sa'; TableRelation = "LT CapSrc Target"; }
        field(11; SB; Code[20]) { Caption = 'SB cap'; CaptionClass = 'LTCSS,sb'; TableRelation = "LT CapSrc Target"; }
        field(12; SC; Code[20]) { Caption = 'SC cap'; CaptionClass = 'LTCSS,sc'; TableRelation = "LT CapSrc Target"; }
        field(13; SD; Code[20]) { Caption = 'SD cap'; CaptionClass = 'LTCSS,sd'; TableRelation = "LT CapSrc Target"; }
        field(14; SE; Code[20]) { Caption = 'SE cap'; CaptionClass = 'LTCSS,se'; TableRelation = "LT CapSrc Target"; }
        field(15; SF; Code[20]) { Caption = 'SF cap'; CaptionClass = 'LTCSS,sf'; TableRelation = "LT CapSrc Target"; }
        field(16; SG; Code[20]) { Caption = 'SG cap'; CaptionClass = 'LTCSS,sg'; TableRelation = "LT CapSrc Target"; }
        field(17; SH; Code[20]) { Caption = 'SH cap'; CaptionClass = 'LTCSS,sh'; TableRelation = "LT CapSrc Target"; }
        field(18; SI; Code[20]) { Caption = 'SI cap'; CaptionClass = '2,0,si'; TableRelation = "LT CapSrc Target"; }
        field(19; SJ; Code[20]) { Caption = 'SJ cap'; CaptionClass = 'LTCSE,sj'; TableRelation = "LT CapSrc Target"; }
        field(20; SK; Code[20]) { Caption = 'SK cap'; CaptionClass = ClsSK(); TableRelation = "LT CapSrc Target"; }
        field(21; SL; Code[20]) { Caption = 'SL cap'; CaptionClass = 'LTCSS,sl'; TableRelation = "LT CapSrc Target"; }
        field(22; SM; Code[20]) { Caption = 'SM cap'; CaptionClass = ClsSM(); TableRelation = "LT CapSrc Target"; }
        field(23; SN; Code[20]) { Caption = 'SN cap'; CaptionClass = 'LTCSQ,sn'; TableRelation = "LT CapSrc Target"; }
        field(24; SV; Code[20]) { Caption = 'SV cap'; CaptionClass = 'LTCSV,sv'; TableRelation = "LT CapSrc Target"; }
        field(25; SX; Code[20]) { Caption = 'SX cap'; CaptionClass = ClsSX(); TableRelation = "LT CapSrc Target"; }
        field(26; A3; Code[20]) { Caption = 'A3 cap'; CaptionClass = '3,AFT three'; TableRelation = "LT CapSrc Target"; }
        field(27; AT; Code[20]) { Caption = 'AT cap'; CaptionClass = 'AFT nocomma'; TableRelation = "LT CapSrc Target"; }
        field(28; AQ; Code[20]) { Caption = 'AQ cap'; CaptionClass = 'LTCSQ,AFT q'; TableRelation = "LT CapSrc Target"; }
        field(29; AX3; Code[20]) { Caption = 'AX3 cap'; CaptionClass = ClsAX3(); TableRelation = "LT CapSrc Target"; }
        field(30; AXT; Code[20]) { Caption = 'AXT cap'; CaptionClass = ClsAXT(); TableRelation = "LT CapSrc Target"; }
        field(31; AXQ; Code[20]) { Caption = 'AXQ cap'; CaptionClass = ClsAXQ(); TableRelation = "LT CapSrc Target"; }
    }

    local procedure ClsSK(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run SK');
        exit('LTCSS,sk');
    end;

    local procedure ClsSM(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run SM');
        exit('LTCSS,sm');
    end;

    local procedure ClsSX(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run SX');
        exit('3,sx three');
    end;

    local procedure ClsAX3(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run AX3');
        exit('3,AFT xthree');
    end;

    local procedure ClsAXT(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run AXT');
        exit('AFT xnocomma');
    end;

    local procedure ClsAXQ(): Text
    var
        Log: Codeunit "LT CapSrc Log";
    begin
        Log.Add('run AXQ');
        exit('LTCSQ,AFT xq');
    end;
}

tableextension 97700 "LT CapSrc Ship Ext" extends Microsoft.Foundation.Shipping."Shipment Method"
{
    procedure LTCapSrcLabels(): Text
    var
        LocalLbl: Label 'tabext local';
    begin
        exit(LocalLbl + '/' + GlobalLbl);
    end;

    var
        GlobalLbl: Label 'tabext global';
}

pageextension 97700 "LT CapSrc Ship Page Ext" extends "Shipment Methods"
{
    procedure LTCapSrcLabels(): Text
    var
        LocalLbl: Label 'pageext local';
    begin
        exit(LocalLbl + '/' + GlobalLbl);
    end;

    var
        GlobalLbl: Label 'pageext global';
}

reportextension 97700 "LT CapSrc Inv Ext" extends "Standard Sales - Invoice"
{
    procedure LTCapSrcLabels(): Text
    var
        LocalLbl: Label 'repext local';
    begin
        exit(LocalLbl + '/' + GlobalLbl);
    end;

    var
        GlobalLbl: Label 'repext global';
}

// Extensions 97701: this app must have no other extension of these two targets (LtCapSrcLabel.al reads their translated labels).
tableextension 97701 "LT CapSrc Agent Ext" extends Microsoft.Foundation.Shipping."Shipping Agent"
{
    procedure LTCapSrcOnlyLabels(): Text
    var
        LocalLbl: Label 'only tabext local';
    begin
        exit(LocalLbl + '/' + GlobalLbl);
    end;

    var
        GlobalLbl: Label 'only tabext global';
}

reportextension 97701 "LT CapSrc Quote Ext" extends "Standard Sales - Quote"
{
    procedure LTCapSrcOnlyLabels(): Text
    var
        LocalLbl: Label 'only repext local';
    begin
        exit(LocalLbl + '/' + GlobalLbl);
    end;

    var
        GlobalLbl: Label 'only repext global';
}

page 97710 "LT CapSrc Card"
{
    PageType = Card;
    SourceTable = "LT CapSrc Row";
    Caption = 'CapSrc Card';

    layout
    {
        area(Content)
        {
            field(DCPlain; Rec.CPlain) { ApplicationArea = All; }
            field(DCL3; Rec.CL3) { ApplicationArea = All; }
            field(DCL3e; Rec.CL3e) { ApplicationArea = All; }
            field(DCLEmpty; Rec.CLEmpty) { ApplicationArea = All; }
            field(DCL2; Rec.CL2) { ApplicationArea = All; }
            field(DCLSub; Rec.CLSub) { ApplicationArea = All; }
            field(DCLSubE; Rec.CLSubE) { ApplicationArea = All; }
            field(DCLNone; Rec.CLNone) { ApplicationArea = All; }
            field(DCLText; Rec.CLText) { ApplicationArea = All; }
            field(DCX3; Rec.CX3) { ApplicationArea = All; }
            field(DCX3e; Rec.CX3e) { ApplicationArea = All; }
            field(DCXEmpty; Rec.CXEmpty) { ApplicationArea = All; }
            field(DCX2; Rec.CX2) { ApplicationArea = All; }
            field(DCXSub; Rec.CXSub) { ApplicationArea = All; }
            field(DCXSubE; Rec.CXSubE) { ApplicationArea = All; }
            field(DCXNone; Rec.CXNone) { ApplicationArea = All; }
            field(DCXText; Rec.CXText) { ApplicationArea = All; }
            field(DMPlain; Rec.MPlain) { ApplicationArea = All; }
            field(DML3; Rec.ML3) { ApplicationArea = All; }
            field(DML3e; Rec.ML3e) { ApplicationArea = All; }
            field(DMLEmpty; Rec.MLEmpty) { ApplicationArea = All; }
            field(DML2; Rec.ML2) { ApplicationArea = All; }
            field(DMLSub; Rec.MLSub) { ApplicationArea = All; }
            field(DMLSubE; Rec.MLSubE) { ApplicationArea = All; }
            field(DMLNone; Rec.MLNone) { ApplicationArea = All; }
            field(DMLText; Rec.MLText) { ApplicationArea = All; }
            field(DMX3; Rec.MX3) { ApplicationArea = All; }
            field(DMX3e; Rec.MX3e) { ApplicationArea = All; }
            field(DMXEmpty; Rec.MXEmpty) { ApplicationArea = All; }
            field(DMX2; Rec.MX2) { ApplicationArea = All; }
            field(DMXSub; Rec.MXSub) { ApplicationArea = All; }
            field(DMXSubE; Rec.MXSubE) { ApplicationArea = All; }
            field(DMXNone; Rec.MXNone) { ApplicationArea = All; }
            field(DMXText; Rec.MXText) { ApplicationArea = All; }
            field(DNPlain; Rec.NPlain) { ApplicationArea = All; }
            field(DNL3e; Rec.NL3e) { ApplicationArea = All; }
            field(DNLEmpty; Rec.NLEmpty) { ApplicationArea = All; }
            field(DNLSubE; Rec.NLSubE) { ApplicationArea = All; }
            field(DNX3e; Rec.NX3e) { ApplicationArea = All; }
            field(DNXEmpty; Rec.NXEmpty) { ApplicationArea = All; }
            field(DNXSubE; Rec.NXSubE) { ApplicationArea = All; }
            field(OCPlain; Rec.CPlain) { ApplicationArea = All; Caption = 'OCPlain own'; }
            field(OCL3; Rec.CL3) { ApplicationArea = All; Caption = 'OCL3 own'; }
            field(OCL3e; Rec.CL3e) { ApplicationArea = All; Caption = 'OCL3e own'; }
            field(OCLEmpty; Rec.CLEmpty) { ApplicationArea = All; Caption = 'OCLEmpty own'; }
            field(OCL2; Rec.CL2) { ApplicationArea = All; Caption = 'OCL2 own'; }
            field(OCLSub; Rec.CLSub) { ApplicationArea = All; Caption = 'OCLSub own'; }
            field(OCLSubE; Rec.CLSubE) { ApplicationArea = All; Caption = 'OCLSubE own'; }
            field(OCLNone; Rec.CLNone) { ApplicationArea = All; Caption = 'OCLNone own'; }
            field(OCLText; Rec.CLText) { ApplicationArea = All; Caption = 'OCLText own'; }
            field(OCX3; Rec.CX3) { ApplicationArea = All; Caption = 'OCX3 own'; }
            field(OCX3e; Rec.CX3e) { ApplicationArea = All; Caption = 'OCX3e own'; }
            field(OCXEmpty; Rec.CXEmpty) { ApplicationArea = All; Caption = 'OCXEmpty own'; }
            field(OCX2; Rec.CX2) { ApplicationArea = All; Caption = 'OCX2 own'; }
            field(OCXSub; Rec.CXSub) { ApplicationArea = All; Caption = 'OCXSub own'; }
            field(OCXSubE; Rec.CXSubE) { ApplicationArea = All; Caption = 'OCXSubE own'; }
            field(OCXNone; Rec.CXNone) { ApplicationArea = All; Caption = 'OCXNone own'; }
            field(OCXText; Rec.CXText) { ApplicationArea = All; Caption = 'OCXText own'; }
            field(MCPlain; Rec.CPlain) { ApplicationArea = All; CaptionML = ENU = 'MCPlain enu', DEU = 'MCPlain deu'; }
            field(MCL3; Rec.CL3) { ApplicationArea = All; CaptionML = ENU = 'MCL3 enu', DEU = 'MCL3 deu'; }
            field(MCL3e; Rec.CL3e) { ApplicationArea = All; CaptionML = ENU = 'MCL3e enu', DEU = 'MCL3e deu'; }
            field(MCLEmpty; Rec.CLEmpty) { ApplicationArea = All; CaptionML = ENU = 'MCLEmpty enu', DEU = 'MCLEmpty deu'; }
            field(MCL2; Rec.CL2) { ApplicationArea = All; CaptionML = ENU = 'MCL2 enu', DEU = 'MCL2 deu'; }
            field(MCLSub; Rec.CLSub) { ApplicationArea = All; CaptionML = ENU = 'MCLSub enu', DEU = 'MCLSub deu'; }
            field(MCLSubE; Rec.CLSubE) { ApplicationArea = All; CaptionML = ENU = 'MCLSubE enu', DEU = 'MCLSubE deu'; }
            field(MCLNone; Rec.CLNone) { ApplicationArea = All; CaptionML = ENU = 'MCLNone enu', DEU = 'MCLNone deu'; }
            field(MCLText; Rec.CLText) { ApplicationArea = All; CaptionML = ENU = 'MCLText enu', DEU = 'MCLText deu'; }
            field(MCX3; Rec.CX3) { ApplicationArea = All; CaptionML = ENU = 'MCX3 enu', DEU = 'MCX3 deu'; }
            field(MCX3e; Rec.CX3e) { ApplicationArea = All; CaptionML = ENU = 'MCX3e enu', DEU = 'MCX3e deu'; }
            field(MCXEmpty; Rec.CXEmpty) { ApplicationArea = All; CaptionML = ENU = 'MCXEmpty enu', DEU = 'MCXEmpty deu'; }
            field(MCX2; Rec.CX2) { ApplicationArea = All; CaptionML = ENU = 'MCX2 enu', DEU = 'MCX2 deu'; }
            field(MCXSub; Rec.CXSub) { ApplicationArea = All; CaptionML = ENU = 'MCXSub enu', DEU = 'MCXSub deu'; }
            field(MCXSubE; Rec.CXSubE) { ApplicationArea = All; CaptionML = ENU = 'MCXSubE enu', DEU = 'MCXSubE deu'; }
            field(MCXNone; Rec.CXNone) { ApplicationArea = All; CaptionML = ENU = 'MCXNone enu', DEU = 'MCXNone deu'; }
            field(MCXText; Rec.CXText) { ApplicationArea = All; CaptionML = ENU = 'MCXText enu', DEU = 'MCXText deu'; }
        }
    }
}

page 97711 "LT CapSrc Seq Card"
{
    PageType = Card;
    SourceTable = "LT CapSrc Seq";
    Caption = 'CapSrc Seq Card';

    layout
    {
        area(Content)
        {
            field(DSG; Rec.SG) { ApplicationArea = All; }
            field(DSH; Rec.SH) { ApplicationArea = All; }
        }
    }
}
