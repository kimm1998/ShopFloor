// table 50104 "Shop Floor Group Member"//to remove
// {
//     DataClassification = CustomerContent;
//     Caption = 'Shop Floor Group Member';
//     DrillDownPageId = "Shop Floor Group Members";
//     LookupPageId = "Shop Floor Group Members";

//     fields
//     {
//         field(1; "Group Code"; Code[20])
//         {
//             DataClassification = CustomerContent;
//             Caption = 'Group Code';
//             TableRelation = "Shop Floor Employee Group";
//         }
//         field(2; "Employee No."; Code[20])
//         {
//             DataClassification = CustomerContent;
//             Caption = 'Employee No.';
//             TableRelation = "Shop Floor Employee";
//         }
//         field(3; "Employee Name"; Text[100])
//         {
//             FieldClass = FlowField;
//             CalcFormula = lookup("Shop Floor Employee".Name where("No." = field("Employee No.")));
//             Caption = 'Employee Name';
//             Editable = false;
//         }
//         field(4; "Role Type"; Option)
//         {
//             FieldClass = FlowField;
//             CalcFormula = lookup("Shop Floor Employee"."Role Type" where("No." = field("Employee No.")));
//             Caption = 'Role Type';
//             OptionMembers = Operator,Supervisor,Manager;
//             OptionCaption = 'Operator,Supervisor,Manager';
//             Editable = false;
//         }
//         field(5; "Production Order No."; code[20])
//         {

//         }
//     }

//     keys
//     {
//         key(PK; "Group Code", "Employee No.")
//         {
//             Clustered = true;
//         }
//         key(Employee; "Employee No.")
//         {
//         }
//     }
// }