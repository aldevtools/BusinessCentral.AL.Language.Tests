xmlport 61651 "XTSA S4SLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.At('HF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('HP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('HG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.At('CF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('CP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('CG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSA State"; 
}

xmlport 61652 "XTSA S4SNVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.At('HF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('HP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('HG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.At('CF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('CP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('CG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSA State"; 
}

xmlport 61653 "XTSA S4SLFF_UZUZ"
{
Direction = Export; Format = FixedText; UseRequestPage = false; TextEncoding = UTF8;
 TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { Width = 5; trigger OnBeforePassField() begin case S.At('HF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(HF1; H.Name) { Width = 4; trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('HP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('HG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { Width = 5; trigger OnBeforePassField() begin case S.At('CF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(CF1; C.Note) { Width = 4; trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('CP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('CG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSA State"; 
}

xmlport 61654 "XTSA S4NLVF_UZUZ"
{
Direction = Export; Format = VariableText; UseRequestPage = false; TextEncoding = UTF8;
FieldDelimiter = '<None>'; FieldSeparator = ','; TableSeparator = '#'; RecordSeparator = '!';
schema { textelement(Root) {
tableelement(H; "XTS Head")
{
MaxOccurs = Unbounded; MinOccurs = Zero;
fieldelement(HF0; H.Id) { trigger OnBeforePassField() begin case S.At('HF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(HF1; H.Name) { trigger OnBeforePassField() begin  end; }
tableelement(C; "XTS Line")
{
MaxOccurs = Unbounded; MinOccurs = Zero;LinkTable = H; LinkFields = ParentId = field(Id);
fieldelement(CF0; C.Id) { trigger OnBeforePassField() begin case S.At('CF') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; end; }
fieldelement(CF1; C.Note) { trigger OnBeforePassField() begin  end; }
trigger OnPreXmlItem() begin case S.At('CP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreC() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('CG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetC(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}

trigger OnPreXmlItem() begin case S.At('HP') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end; if S.PreH() then currXMLport.Break(); end;
trigger OnAfterGetRecord() begin case S.At('HG') of 1: currXMLport.TableSeparator := '$'; 2: currXMLport.TableSeparator := '!'; 3: currXMLport.RecordSeparator := '$'; end;
case S.GetH(H, C) of 1: currXMLport.Skip(); 2: currXMLport.Break(); 3: currXMLport.Quit(); end; end;
}
} }
trigger OnPostXmlPort() begin S.Post(H, C); end;
var S: Codeunit "XTSA State"; 
}
