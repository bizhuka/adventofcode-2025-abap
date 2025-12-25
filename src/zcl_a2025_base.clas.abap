CLASS zcl_a2025_base DEFINITION ABSTRACT PUBLIC CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES:
      ty_big_int TYPE int8,
      tt_big_int TYPE STANDARD TABLE OF int8 WITH EMPTY KEY.

    INTERFACES if_oo_adt_classrun.

    DATA:
      mo_out TYPE REF TO if_oo_adt_classrun_out.

    METHODS:
      init_tables ABSTRACT IMPORTING it_input       TYPE string_table,
      get_result1 ABSTRACT RETURNING VALUE(rv_sum)  TYPE ty_big_int,
      get_result2 ABSTRACT RETURNING VALUE(rv_sum)  TYPE ty_big_int.
ENDCLASS.



CLASS zcl_a2025_base IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    mo_out = out.

    DATA(lv_class_name) = CAST cl_abap_classdescr( cl_abap_classdescr=>describe_by_object_ref( me ) )->absolute_name.
    DATA(lv_offset)     = strlen( lv_class_name ) - 2.
    DATA(lv_cl_number)  = lv_class_name+lv_offset(2).

    DATA(lo_file) = CAST zif_xtt_file( NEW zcl_xtt_file_smw0( |Z2025_{ lv_cl_number }.TXT| ) ).
    lo_file->get_content( IMPORTING ev_as_string = DATA(lv_content)  ).
    SPLIT lv_content AT cl_abap_char_utilities=>cr_lf INTO TABLE DATA(lt_input).
    init_tables( lt_input ).

    out->write( |Result1 = { get_result1( ) }| ).

    out->write( |Result2 = { get_result2( ) }| ).
  ENDMETHOD.
ENDCLASS.
