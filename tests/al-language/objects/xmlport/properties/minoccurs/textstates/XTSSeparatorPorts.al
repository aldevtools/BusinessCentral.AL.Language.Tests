xmlport 61611 "XTSS S0SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61612 "XTSS S1SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61613 "XTSS S2SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61614 "XTSS S3SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61615 "XTSS S4SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61616 "XTSS S5SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61617 "XTSS S6SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61618 "XTSS S7SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine><NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61619 "XTSS S0SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61620 "XTSS S1SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61621 "XTSS S2SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61622 "XTSS S3SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61623 "XTSS S4SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61624 "XTSS S5SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61625 "XTSS S6SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61626 "XTSS S7SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine><NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61627 "XTSS S0SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;

schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61628 "XTSS S1SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61629 "XTSS S2SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61630 "XTSS S3SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '<NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61631 "XTSS S4SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61632 "XTSS S5SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61633 "XTSS S6SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '<NewLine>#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61634 "XTSS S7SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '<NewLine><NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61635 "XTSS S0NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61636 "XTSS S1NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61637 "XTSS S2NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61638 "XTSS S3NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61639 "XTSS S4NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61640 "XTSS S5NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#<NewLine>';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61641 "XTSS S6NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine>#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61642 "XTSS S7NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '<NewLine><NewLine>'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61643 "XTSS S2ONEVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; C: Record "XTS Line";
}

xmlport 61644 "XTSS S2ONEVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; C: Record "XTS Line";
}

xmlport 61645 "XTSS S2ONEFF_UZUZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; C: Record "XTS Line";
}

xmlport 61646 "XTSS S2SLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61647 "XTSS S2SLVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61648 "XTSS S2SLFF_UZUZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61649 "XTSS S2NLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}

xmlport 61650 "XTSS S2NLVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSS State"; 
}
