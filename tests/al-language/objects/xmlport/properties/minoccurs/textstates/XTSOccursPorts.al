xmlport 61500 "XTSO ONEVF_OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61501 "XTSO ONEVF_O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61502 "XTSO ONEVF_UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61503 "XTSO ONEVF_U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61504 "XTSO ONEVT_OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61505 "XTSO ONEFF_OZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; }
fieldelement(HF1; H.Name) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61506 "XTSO ONEFF_UZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; }
fieldelement(HF1; H.Name) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; C: Record "XTS Line";
}

xmlport 61507 "XTSO SLVF_OZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61508 "XTSO SLVF_OZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61509 "XTSO SLVF_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61510 "XTSO SLVF_OZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61511 "XTSO SLVF_O1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61512 "XTSO SLVF_O1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61513 "XTSO SLVF_O1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61514 "XTSO SLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61515 "XTSO SLVF_UZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61516 "XTSO SLVF_UZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61517 "XTSO SLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61518 "XTSO SLVF_UZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61519 "XTSO SLVF_U1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61520 "XTSO SLVF_U1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61521 "XTSO SLVF_U1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61522 "XTSO SLVF_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61523 "XTSO SLVT_OZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61524 "XTSO SLVT_OZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61525 "XTSO SLVT_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61526 "XTSO SLVT_OZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61527 "XTSO SLVT_O1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61528 "XTSO SLVT_O1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61529 "XTSO SLVT_O1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61530 "XTSO SLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61531 "XTSO SLVT_UZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61532 "XTSO SLVT_UZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61533 "XTSO SLVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61534 "XTSO SLVT_UZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61535 "XTSO SLVT_U1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61536 "XTSO SLVT_U1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61537 "XTSO SLVT_U1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61538 "XTSO SLVT_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61539 "XTSO SLVM_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61540 "XTSO SLVM_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61541 "XTSO SLVM_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61542 "XTSO SLVM_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61543 "XTSO SLFF_OZUZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; }
fieldelement(HF1; H.Name) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; }
fieldelement(CF1; C.Note) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61544 "XTSO SLFF_O1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; }
fieldelement(HF1; H.Name) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; }
fieldelement(CF1; C.Note) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61545 "XTSO SLFF_UZUZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; }
fieldelement(HF1; H.Name) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; }
fieldelement(CF1; C.Note) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61546 "XTSO SLFF_U1U1"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { Width = 5; }
fieldelement(HF1; H.Name) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; }
fieldelement(CF1; C.Note) { Width = 4; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61547 "XTSO SUVF_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61548 "XTSO SUVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61549 "XTSO SUVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61550 "XTSO SUVF_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61551 "XTSO SUVT_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61552 "XTSO SUVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61553 "XTSO SUVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61554 "XTSO SUVT_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61555 "XTSO SUVM_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61556 "XTSO SUVM_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61557 "XTSO SUVM_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61558 "XTSO SUVM_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61559 "XTSO NLVF_OZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61560 "XTSO NLVF_OZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61561 "XTSO NLVF_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61562 "XTSO NLVF_OZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61563 "XTSO NLVF_O1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61564 "XTSO NLVF_O1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61565 "XTSO NLVF_O1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61566 "XTSO NLVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61567 "XTSO NLVF_UZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61568 "XTSO NLVF_UZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61569 "XTSO NLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61570 "XTSO NLVF_UZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61571 "XTSO NLVF_U1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61572 "XTSO NLVF_U1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61573 "XTSO NLVF_U1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61574 "XTSO NLVF_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61575 "XTSO NLVT_OZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61576 "XTSO NLVT_OZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61577 "XTSO NLVT_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61578 "XTSO NLVT_OZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61579 "XTSO NLVT_O1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61580 "XTSO NLVT_O1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61581 "XTSO NLVT_O1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61582 "XTSO NLVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61583 "XTSO NLVT_UZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61584 "XTSO NLVT_UZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61585 "XTSO NLVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61586 "XTSO NLVT_UZU1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61587 "XTSO NLVT_U1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61588 "XTSO NLVT_U1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61589 "XTSO NLVT_U1UZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61590 "XTSO NLVT_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61591 "XTSO NLVM_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61592 "XTSO NLVM_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61593 "XTSO NLVM_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61594 "XTSO NLVM_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61595 "XTSO NUVF_OZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61596 "XTSO NUVF_OZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61597 "XTSO NUVF_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61598 "XTSO NUVF_O1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61599 "XTSO NUVF_O1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61600 "XTSO NUVF_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61601 "XTSO NUVF_UZOZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61602 "XTSO NUVF_UZO1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61603 "XTSO NUVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61604 "XTSO NUVF_U1OZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Zero;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61605 "XTSO NUVF_U1O1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Once; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61606 "XTSO NUVF_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(HF0; H.Id) { }
fieldelement(HF1; H.Name) { }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
fieldelement(CF0; C.Id) { }
fieldelement(CF1; C.Note) { }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61607 "XTSO NUVT_OZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61608 "XTSO NUVT_O1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Once; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61609 "XTSO NUVT_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}

xmlport 61610 "XTSO NUVT_U1U1"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(HT0) { trigger OnBeforePassVariable() begin HT0 := Format(H.Id); end; }
textelement(HT1) { trigger OnBeforePassVariable() begin HT1 := Format(H.Name); end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Once;
textelement(CT0) { trigger OnBeforePassVariable() begin CT0 := Format(C.Id); end; }
textelement(CT1) { trigger OnBeforePassVariable() begin CT1 := Format(C.Note); end; }
trigger OnPreXmlItem() begin if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: C.Next(); 5: C.SetFilter(Id, '<>%1', C.Id + 10); end; end;
}

trigger OnPreXmlItem() begin if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); 4: H.Next(); 5: H.SetFilter(Id, '<>%1', H.Id + 10); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSO State"; 
}
