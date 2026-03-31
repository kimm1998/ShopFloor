report 50100 "Shop Floor Employee QR"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Shop Floor Employee QR';

    DefaultRenderingLayout = "ShopFloorEmployeeQR";

    dataset
    {
        dataitem(Employee; "Shop Floor Employee")
        {
            RequestFilterFields = "No.";
            column(EmployeeNo; "No.")
            {
                IncludeCaption = true;
            }
            column(BarcodeFont; BarcodeFontFamily)
            {
            }
            column(Name; Name)
            { }
            column(QRCodeImage; QRCodeText) { }

            trigger OnAfterGetRecord()
            var
                BarcodeHelper: Codeunit "QR Helper";
            begin
                QRCodeText := BarcodeHelper.EncodeQRCode("No.");
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group(Group)
                {
                }
            }
        }
    }
    rendering
    {
        layout("ShopFloorEmployeeQR")
        {
            Type = RDLC;
            LayoutFile = 'Layouts/ShopFloorEmployeeQR.rdl';
        }
    }

    var
        QRCodeText: Text;
        BarcodeFontFamily: Text;

}
