procedure InitArquivos;
begin
  SetArrayLength(Rel, 5); SetArrayLength(Patch, 5); SetArrayLength(HOrig, 5);
  SetArrayLength(HNovo, 5); SetArrayLength(Gerado, 5); SetArrayLength(Estado, 5);
  Rel[0] := 'asset\archive\data1.arc'; Patch[0] := 'data1.arc.hdiff';
  HOrig[0] := 'ffef55972b9e5fbbf9c40b46384318b0ecc9565443aad32971ba8890dfd6d8f8'; HNovo[0] := '96da20dc6ecbd286a5861114b6c85a302104c336a35dafde15db351b0a76f723';
  Rel[1] := 'asset\archive\data4.arc'; Patch[1] := 'data4.arc.hdiff';
  HOrig[1] := 'edfe8d62ae93026703e3524aae033918ee8de7d535b96aad02de0847247058db'; HNovo[1] := '9e9a6a781b1de9564bbbfd372e3e3ae36bb54a3ef73dbe78fd1f2152953462ab';
  Rel[2] := 'asset\fdata\release\esES\0xd4e2f726.fdata'; Patch[2] := '0xd4e2f726.fdata.hdiff';
  HOrig[2] := '17d498ba3915e788e255af6c28116aa4b7b967ad8029c2e22d46c1913ecd9bf6'; HNovo[2] := '52ce55bbf249afacc923ec8efc20288327b87ad9c37da04ee17e71771deefffc';
  Rel[3] := 'asset\fdata\release\root.SLE_Texture.esES.lang'; Patch[3] := 'root.SLE_Texture.esES.lang.hdiff';
  HOrig[3] := '115f6a7876d338fb9883967033dc053164a7a3840284131d4444a667414737ac'; HNovo[3] := 'ec3a0c5023d19459977abf1c9d11c7671482e317aabea47112ba8a073b90f627';
  Rel[4] := 'asset\mr\TutorialMovie_Combat_92_1.webm'; Patch[4] := 'TutorialMovie_Combat_92_1.webm.hdiff';
  HOrig[4] := '3df58f36cb34921c543035ecf75cf0f32e57230c89fcd22ae37b3ab86a1af5f1'; HNovo[4] := 'b443e5b958bd3f0da012ac7491ee2ad44e821e52b8cf7257b4d56adba16e6c38';
end;
