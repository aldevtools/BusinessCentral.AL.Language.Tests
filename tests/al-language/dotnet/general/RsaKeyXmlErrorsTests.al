// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/application/system-application/codeunit/system.security.encryption.rsa
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); System Application codeunits "Cryptography Management", "Signature Key", RSA and RSACryptoServiceProvider
// Probe (al-runner issue 11501): the AL error text and code when the key XML given to the RSA functions of the System Application is broken.
//   The key goes to the .NET method FromXmlString, outside a TryFunction. Valid keys are made at run time.
//   Test name: <call>_<key>.
//   Call CmSignPss: Cryptography Management.SignData(Text, key, SHA256, Pss, OutStream).
//   Call CmSign: Cryptography Management.SignData(Text, key, SHA256, OutStream).
//   Call CmVerify: "Signature Key".FromXmlString(key), then Cryptography Management.VerifyData(Text, "Signature Key", SHA256, InStream).
//   Call RsaSign: RSA.SignData.
//   Call RsaVerify: RSA.VerifyData.
//   Call RsaEncrypt: RSA.Encrypt.
//   Call RsaDecrypt: RSA.Decrypt.
//   Call CspSign: RSACryptoServiceProvider.SignData.
//   Call CspVerify: RSACryptoServiceProvider.VerifyData.
//   Call CspEncrypt: RSACryptoServiceProvider.Encrypt.
//   Call CspDecrypt: RSACryptoServiceProvider.Decrypt.
//   Key Empty: an empty text.
//   Key Blank: one space.
//   Key PlainText: text that is not XML.
//   Key NotClosed: XML without the end tag.
//   Key OtherRoot: the elements of a valid public key in another root element.
//   Key RootOnly: the root element without content.
//   Key UnknownChild: the root element with an unknown element only.
//   Key NoModulus: a public key without Modulus.
//   Key ModulusEmpty: an empty Modulus.
//   Key ModulusNotBase64: a Modulus that is not Base64.
//   Key ModulusShort: a Modulus of three bytes.
//   Key NoExponent: a public key without Exponent.
//   Key ExponentNotBase64: an Exponent that is not Base64.
//   Key DNotBase64: a public key with a D that is not Base64.
//   Key DWithoutPrimes: a public key with a D but without P and Q.
//   Key PublicOnly: a valid public key.
//   Key Valid: a valid private key (control).
//   Raises_*: the statement under asserterror instead of in a TryFunction.
//   Decrypt gets data that no key encrypted, and Verify gets a signature that no key made.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
// BC versions: 27, 28, 29

codeunit 80090 "NET RSA Key Xml Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure NewPublicKey() PublicKey: Text
    var
        RSACryptoServiceProvider: Codeunit RSACryptoServiceProvider;
        PrivateKey: SecretText;
    begin
        RSACryptoServiceProvider.CreateRSAKeyPair(PublicKey, PrivateKey);
    end;

    local procedure NewPrivateKey(): SecretText
    var
        RSA: Codeunit RSA;
    begin
        RSA.InitializeRSA(2048);
        exit(RSA.ToSecretXmlString(true));
    end;

    local procedure KeyOf(Shape: Text): SecretText
    var
        KeyText: Text;
    begin
        if Shape = 'Valid' then
            exit(NewPrivateKey());
        KeyText := KeyTextOf(Shape);
        exit(KeyText);
    end;

    local procedure KeyTextOf(Shape: Text): Text
    var
        Pub: Text;
    begin
        Pub := NewPublicKey();
        case Shape of
            'Empty':
                exit('');
            'Blank':
                exit(' ');
            'PlainText':
                exit('abc');
            'NotClosed':
                exit('<RSAKeyValue>');
            'OtherRoot':
                exit(Pub.Replace('RSAKeyValue', 'OtherKey'));
            'RootOnly':
                exit('<RSAKeyValue/>');
            'UnknownChild':
                exit('<RSAKeyValue><Invalid>Data</Invalid></RSAKeyValue>');
            'NoModulus':
                exit('<RSAKeyValue><Exponent>AQAB</Exponent></RSAKeyValue>');
            'ModulusEmpty':
                exit('<RSAKeyValue><Modulus></Modulus><Exponent>AQAB</Exponent></RSAKeyValue>');
            'ModulusNotBase64':
                exit('<RSAKeyValue><Modulus>!!!</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>');
            'ModulusShort':
                exit('<RSAKeyValue><Modulus>AQAB</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>');
            'NoExponent':
                exit(Pub.Replace('<Exponent>AQAB</Exponent>', ''));
            'ExponentNotBase64':
                exit(Pub.Replace('AQAB</Exponent>', '!!!</Exponent>'));
            'DNotBase64':
                exit(Pub.Replace('</RSAKeyValue>', '<D>!!!</D></RSAKeyValue>'));
            'DWithoutPrimes':
                exit(Pub.Replace('</RSAKeyValue>', '<D>AQAB</D></RSAKeyValue>'));
            'PublicOnly':
                exit(Pub);
        end;
        Error('Unknown key shape %1', Shape);
    end;

    [TryFunction]
    local procedure TryCall(CallName: Text; KeyXml: SecretText; var Outcome: Text)
    begin
        DoCall(CallName, KeyXml, Outcome);
    end;

    local procedure DoCall(CallName: Text; KeyXml: SecretText; var Outcome: Text)
    var
        CryptographyManagement: Codeunit "Cryptography Management";
        RSA: Codeunit RSA;
        RSACryptoServiceProvider: Codeunit RSACryptoServiceProvider;
        SignatureKey: Codeunit "Signature Key";
        InBlob: Codeunit "Temp Blob";
        OutBlob: Codeunit "Temp Blob";
        InStr: InStream;
        InStr2: InStream;
        OutStr: OutStream;
        Verified: Boolean;
    begin
        InBlob.CreateOutStream(OutStr);
        OutStr.WriteText('abc');
        InBlob.CreateInStream(InStr);
        InBlob.CreateInStream(InStr2);
        OutBlob.CreateOutStream(OutStr);
        case CallName of
            'CmSignPss':
                CryptographyManagement.SignData('abc', KeyXml, Enum::"Hash Algorithm"::SHA256, Enum::"RSA Signature Padding"::Pss, OutStr);
            'CmSign':
                CryptographyManagement.SignData('abc', KeyXml, Enum::"Hash Algorithm"::SHA256, OutStr);
            'CmVerify':
                begin
                    SignatureKey.FromXmlString(KeyXml);
                    Verified := CryptographyManagement.VerifyData('abc', SignatureKey, Enum::"Hash Algorithm"::SHA256, InStr);
                end;
            'RsaSign':
                RSA.SignData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, Enum::"RSA Signature Padding"::Pss, OutStr);
            'RsaVerify':
                Verified := RSA.VerifyData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, Enum::"RSA Signature Padding"::Pss, InStr2);
            'RsaEncrypt':
                RSA.Encrypt(KeyXml, InStr, true, OutStr);
            'RsaDecrypt':
                RSA.Decrypt(KeyXml, InStr, true, OutStr);
            'CspSign':
                RSACryptoServiceProvider.SignData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, OutStr);
            'CspVerify':
                Verified := RSACryptoServiceProvider.VerifyData(KeyXml, InStr, Enum::"Hash Algorithm"::SHA256, InStr2);
            'CspEncrypt':
                RSACryptoServiceProvider.Encrypt(KeyXml, InStr, true, OutStr);
            'CspDecrypt':
                RSACryptoServiceProvider.Decrypt(KeyXml, InStr, true, OutStr);
        end;
        Outcome := 'length ' + Format(OutBlob.Length()) + ' verified ' + Format(Verified, 0, 9);
    end;

    local procedure ObserveCall(CallName: Text; Shape: Text; var Observer: Codeunit "Probe Observer")
    var
        KeyXml: SecretText;
        Outcome: Text;
    begin
        KeyXml := KeyOf(Shape);
        ClearLastError();
        if TryCall(CallName, KeyXml, Outcome) then
            Observer.Observe('result', Outcome)
        else
            Observer.ObserveError('error');
    end;

    [Test]
    procedure CmSignPss_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_Blank()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'Blank', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_NotClosed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'NotClosed', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_OtherRoot()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'OtherRoot', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_RootOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'RootOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_NoModulus()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'NoModulus', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_ModulusEmpty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'ModulusEmpty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_ModulusShort()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'ModulusShort', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_NoExponent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'NoExponent', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_ExponentNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'ExponentNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_DNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'DNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_DWithoutPrimes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'DWithoutPrimes', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSignPss_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSignPss', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSign_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSign_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSign_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSign_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSign_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmSign_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmSign', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmVerify_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmVerify_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmVerify_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmVerify_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmVerify_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CmVerify_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CmVerify', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaSign_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaSign_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaSign_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaSign_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaSign_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaSign_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaSign', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaVerify_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaVerify_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaVerify_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaVerify_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaVerify_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaVerify_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaVerify', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaEncrypt_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaEncrypt_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaEncrypt_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaEncrypt_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaEncrypt_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaEncrypt_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaEncrypt', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaDecrypt_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaDecrypt_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaDecrypt_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaDecrypt_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaDecrypt_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure RsaDecrypt_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('RsaDecrypt', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspSign_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspSign_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspSign_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspSign_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspSign_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspSign_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspSign', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspVerify_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspVerify_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspVerify_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspVerify_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspVerify_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspVerify_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspVerify', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspEncrypt_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspEncrypt_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspEncrypt_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspEncrypt_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspEncrypt_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspEncrypt_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspEncrypt', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspDecrypt_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'Empty', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspDecrypt_PlainText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'PlainText', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspDecrypt_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'UnknownChild', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspDecrypt_ModulusNotBase64()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'ModulusNotBase64', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspDecrypt_PublicOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'PublicOnly', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure CspDecrypt_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveCall('CspDecrypt', 'Valid', Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Raises_CmSignPss_Empty()
    var
        Observer: Codeunit "Probe Observer";
        KeyXml: SecretText;
        Outcome: Text;
    begin
        KeyXml := KeyOf('Empty');
        ClearLastError();
        asserterror DoCall('CmSignPss', KeyXml, Outcome);
        Observer.ObserveError('error');
        Observer.Finish();
    end;

    [Test]
    procedure Raises_CmSignPss_UnknownChild()
    var
        Observer: Codeunit "Probe Observer";
        KeyXml: SecretText;
        Outcome: Text;
    begin
        KeyXml := KeyOf('UnknownChild');
        ClearLastError();
        asserterror DoCall('CmSignPss', KeyXml, Outcome);
        Observer.ObserveError('error');
        Observer.Finish();
    end;
}
