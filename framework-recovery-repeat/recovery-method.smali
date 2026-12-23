
.method private kpadRecoverPrimaryLocked(Lcom/android/server/display/DisplayDevice;)V
 .locals 6
 iget-object v0, p0, Lcom/android/server/display/LogicalDisplayMapper;->mDeviceState:Landroid/hardware/devicestate/DeviceState;
 invoke-virtual {v0}, Landroid/hardware/devicestate/DeviceState;->getIdentifier()I
 move-result v0
 const/4 v1, 0x1
 if-ne v0, v1, :done
 invoke-virtual {p1}, Lcom/android/server/display/DisplayDevice;->getUniqueId()Ljava/lang/String;
 move-result-object v0
 const-string v1, "local:4639175559211316225"
 invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v0
 if-eqz v0, :done
 const/4 v0, 0x0
 invoke-virtual {p0, v0}, Lcom/android/server/display/LogicalDisplayMapper;->getDisplayLocked(I)Lcom/android/server/display/LogicalDisplay;
 move-result-object v0
 if-eqz v0, :done
 invoke-virtual {v0}, Lcom/android/server/display/LogicalDisplay;->getPrimaryDisplayDeviceLocked()Lcom/android/server/display/DisplayDevice;
 move-result-object v1
 if-ne v1, p1, :done
 iget-object v1, p0, Lcom/android/server/display/LogicalDisplayMapper;->mLogicalDisplays:Landroid/util/SparseArray;
 const/4 v2, 0x0
 :loop
 invoke-virtual {v1}, Landroid/util/SparseArray;->size()I
 move-result v3
 if-ge v2, v3, :done
 invoke-virtual {v1, v2}, Landroid/util/SparseArray;->valueAt(I)Ljava/lang/Object;
 move-result-object v3
 check-cast v3, Lcom/android/server/display/LogicalDisplay;
 invoke-virtual {v3}, Lcom/android/server/display/LogicalDisplay;->getPrimaryDisplayDeviceLocked()Lcom/android/server/display/DisplayDevice;
 move-result-object v4
 if-eqz v4, :next
 invoke-virtual {v4}, Lcom/android/server/display/DisplayDevice;->getUniqueId()Ljava/lang/String;
 move-result-object v4
 const-string v1, "local:4627039422300187648"
 invoke-virtual {v1, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
 move-result v4
 if-eqz v4, :reload
 invoke-virtual {v3}, Lcom/android/server/display/LogicalDisplay;->getPrimaryDisplayDeviceLocked()Lcom/android/server/display/DisplayDevice;
 move-result-object v4
 invoke-virtual {v4}, Lcom/android/server/display/DisplayDevice;->getDisplayDeviceInfoLocked()Lcom/android/server/display/DisplayDeviceInfo;
 move-result-object v5
 iget-object v5, v5, Lcom/android/server/display/DisplayDeviceInfo;->address:Landroid/view/DisplayAddress;
 iget-object v1, p0, Lcom/android/server/display/LogicalDisplayMapper;->mDisplayDeviceRepo:Lcom/android/server/display/DisplayDeviceRepository;
 invoke-virtual {v1, v5}, Lcom/android/server/display/DisplayDeviceRepository;->getByAddressLocked(Landroid/view/DisplayAddress;)Lcom/android/server/display/DisplayDevice;
 move-result-object v5
 if-ne v4, v5, :done
 invoke-virtual {v0, v3}, Lcom/android/server/display/LogicalDisplay;->swapDisplaysLocked(Lcom/android/server/display/LogicalDisplay;)V
 const/4 v1, 0x1
 invoke-virtual {p0, v0, v1}, Lcom/android/server/display/LogicalDisplayMapper;->setEnabledLocked(Lcom/android/server/display/LogicalDisplay;Z)V
 iget-object v0, p0, Lcom/android/server/display/LogicalDisplayMapper;->mDeviceStateToLayoutMap:Lcom/android/server/display/DeviceStateToLayoutMap;
 const/4 v1, 0x1
 iget-object v2, p0, Lcom/android/server/display/LogicalDisplayMapper;->mKpadSavedTrialLayout:Lcom/android/server/display/layout/Layout;
 if-nez v2, :use_fallback
 invoke-virtual {v0, v1}, Lcom/android/server/display/DeviceStateToLayoutMap;->get(I)Lcom/android/server/display/layout/Layout;
 move-result-object v2
 iput-object v2, p0, Lcom/android/server/display/LogicalDisplayMapper;->mKpadSavedTrialLayout:Lcom/android/server/display/layout/Layout;
 :use_fallback
 const/4 v2, 0x0
 invoke-virtual {v0, v2}, Lcom/android/server/display/DeviceStateToLayoutMap;->get(I)Lcom/android/server/display/layout/Layout;
 move-result-object v2
 invoke-virtual {v0, v1, v2}, Lcom/android/server/display/DeviceStateToLayoutMap;->put(ILcom/android/server/display/layout/Layout;)V
 invoke-direct {p0}, Lcom/android/server/display/LogicalDisplayMapper;->applyLayoutLocked()V
 const-string v0, "KPadPrimaryRecovery"
 const-string v1, "DP removed; logical display 0 retained on panel; trial layout temporarily held"
 invoke-static {v0, v1}, Landroid/util/Slog;->i(Ljava/lang/String;Ljava/lang/String;)I
 return-void
 :reload
 iget-object v1, p0, Lcom/android/server/display/LogicalDisplayMapper;->mLogicalDisplays:Landroid/util/SparseArray;
 :next
 add-int/lit8 v2, v2, 0x1
 goto :loop
 :done
 return-void
.end method

.method private kpadRestoreTrialLayoutLocked(Landroid/hardware/devicestate/DeviceState;)V
 .locals 3
 invoke-virtual {p1}, Landroid/hardware/devicestate/DeviceState;->getIdentifier()I
 move-result v0
 if-nez v0, :done
 iget-object v0, p0, Lcom/android/server/display/LogicalDisplayMapper;->mKpadSavedTrialLayout:Lcom/android/server/display/layout/Layout;
 if-eqz v0, :done
 iget-object v1, p0, Lcom/android/server/display/LogicalDisplayMapper;->mDeviceStateToLayoutMap:Lcom/android/server/display/DeviceStateToLayoutMap;
 const/4 v2, 0x1
 invoke-virtual {v1, v2, v0}, Lcom/android/server/display/DeviceStateToLayoutMap;->put(ILcom/android/server/display/layout/Layout;)V
 const/4 v0, 0x0
 iput-object v0, p0, Lcom/android/server/display/LogicalDisplayMapper;->mKpadSavedTrialLayout:Lcom/android/server/display/layout/Layout;
 const-string v0, "KPadPrimaryRecovery"
 const-string v1, "State 0 requested; trial layout restored"
 invoke-static {v0, v1}, Landroid/util/Slog;->i(Ljava/lang/String;Ljava/lang/String;)I
 :done
 return-void
.end method
