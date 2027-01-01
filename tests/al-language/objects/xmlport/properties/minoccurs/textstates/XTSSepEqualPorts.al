xmlport 61655 "XTSE S4ONEVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; C: Record "XTS Line";
}

xmlport 61656 "XTSE S4ONEVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; C: Record "XTS Line";
}

xmlport 61657 "XTSE S4SLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; 
}

xmlport 61658 "XTSE S4SLVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; 
}

xmlport 61659 "XTSE S4NLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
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
var S: Codeunit "XTSE State"; 
}

xmlport 61660 "XTSE S4NLVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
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
var S: Codeunit "XTSE State"; 
}

xmlport 61661 "XTSE S8ONEVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; C: Record "XTS Line";
}

xmlport 61662 "XTSE S8ONEVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; C: Record "XTS Line";
}

xmlport 61663 "XTSE S8SNVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; 
}

xmlport 61664 "XTSE S8NLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = ',';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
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
var S: Codeunit "XTSE State"; 
}

xmlport 61665 "XTSE S9ONEVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = ','; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; C: Record "XTS Line";
}

xmlport 61666 "XTSE S9ONEVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = ','; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; C: Record "XTS Line";
}

xmlport 61667 "XTSE S9SNVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = ','; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSE State"; 
}

xmlport 61668 "XTSE S9NLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = ','; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin case S.Col('H', H.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 0) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin case S.Col('C', C.Id, 1) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: currXMLport.BreakUnbound(); end; end; }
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
var S: Codeunit "XTSE State"; 
}
