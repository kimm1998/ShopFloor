codeunit 50132 "QR Helper"
{
    procedure EncodeQRCode(InputText: Text): Text
    var
        BarcodeSymbology2D: Enum "Barcode Symbology 2D";
        BarcodeProvider2D: Interface "Barcode Font Provider 2D";
    begin
        BarcodeSymbology2D := BarcodeSymbology2D::"QR-Code";
        BarcodeProvider2D := Enum::"Barcode Font Provider 2D"::IDAutomation2D;
        exit(BarcodeProvider2D.EncodeFont(InputText, BarcodeSymbology2D));
    end;
}
