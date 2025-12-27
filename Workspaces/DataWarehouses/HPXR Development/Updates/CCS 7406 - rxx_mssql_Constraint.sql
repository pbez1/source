  
alter table stage.rxxvrdsc
  add constraint rxxvrdsc_pk primary key
  (variance_identifier)
go

alter table stage.rxxcncpt
  add constraint rxxcncpt_pk primary key
  (concept_type_id)
go

alter table stage.rxxextxt
  add constraint rxxextxt_pk primary key
  (external_source
  ,external_source_code
  ,text_line_sequence)
go

alter table stage.rxxexver
  add constraint rxxexver_pk primary key
  (external_source
  ,external_source_set
  ,version)
go

alter table stage.rxxexcon
  add constraint rxxexcon_pk primary key
  (external_source
  ,external_source_code)
go

alter table stage.rxxxor
  add constraint rxxxor_pk primary key
  (external_source
  ,external_source_code
  ,concept_type_id
  ,concept_value)
go

--alter table stage.rxxdict
--  add constraint dixdict_pk primary key
--  (field_identifier)
--go

alter table stage.rxxret
  add constraint rxxret_pk primary key
  (external_source_1
  ,external_source_code_1
  ,external_source_2
  ,external_source_code_2)
go

alter table stage.rxxexrel
  add constraint rxxexrel_pk primary key
  (external_source
  ,external_source_code_1
  ,external_source_code_2)
go


               


