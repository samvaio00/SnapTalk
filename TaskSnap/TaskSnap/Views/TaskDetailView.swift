import SwiftUI

struct TaskDetailView: View {
    let task: TaskEntity
    @ObservedObject var taskViewModel: TaskViewModel
    let onComplete: (TaskEntity) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var showingCompleteConfirmation = false
    @State private var showingDeleteConfirmation = false
    @State private var showingImagePicker = false
    @State private var showingPhotoLibrary = false
    @State private var showingCompletionOptions = false
    @State private var showingFocusTimer = false
    @State private var afterImage: UIImage?
    
    // For adding before image to existing tasks
    @State private var showingBeforeImageOptions = false
    @State private var beforeImage: UIImage?
    @State private var isPickingBeforeImage = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Task Image Section
                    taskImageSection
                    
                    // Task Info
                    taskInfoSection
                    
                    // Action Buttons
                    actionButtonsSection
                    
                    // Task Metadata
                    metadataSection
                }
                .padding()
            }
            .navigationTitle("Task Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                    .accessibilityLabel("Close")
                    .accessibilityHint("Closes task details and returns to dashboard")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            Label("Delete Task", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .accessibilityLabel("More options")
                            .accessibilityHint("Opens menu with additional task options")
                    }
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                CameraImagePicker(
                    image: isPickingBeforeImage ? $beforeImage : $afterImage,
                    isPresented: $showingImagePicker
                )
            }
            .sheet(isPresented: $showingPhotoLibrary) {
                PhotoLibraryPicker(
                    image: isPickingBeforeImage ? $beforeImage : $afterImage,
                    isPresented: $showingPhotoLibrary
                )
            }
            .sheet(isPresented: $showingFocusTimer) {
                FocusTimerView(
                    task: task,
                    taskViewModel: taskViewModel,
                    onComplete: { completedTask in
                        showingFocusTimer = false
                        onComplete(completedTask)
                    }
                )
            }
            .confirmationDialog("Complete Task", isPresented: $showingCompletionOptions, titleVisibility: .visible) {
                Button("Take Photo") {
                    isPickingBeforeImage = false
                    showingImagePicker = true
                }
                Button("Choose from Library") {
                    isPickingBeforeImage = false
                    showingPhotoLibrary = true
                }
                Button("Complete without Photo") {
                    // Complete without adding an after photo
                    completeTask()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Take an after photo to celebrate your accomplishment, or complete without one.")
            }
            .confirmationDialog("Add Before Photo", isPresented: $showingBeforeImageOptions, titleVisibility: .visible) {
                Button("Take Photo") {
                    isPickingBeforeImage = true
                    showingImagePicker = true
                }
                Button("Choose from Library") {
                    isPickingBeforeImage = true
                    showingPhotoLibrary = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Document the current state before you start this task.")
            }
            .alert("Complete Task?", isPresented: $showingCompleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Complete", role: .none) {
                    completeTask()
                }
            } message: {
                Text("Take an after photo to celebrate your accomplishment!")
            }
            .alert("Delete Task?", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    deleteTask()
                }
            } message: {
                Text("This action cannot be undone.")
            }
            .onChange(of: afterImage) { _, newImage in
                if newImage != nil {
                    showingCompleteConfirmation = true
                }
            }
            .onChange(of: beforeImage) { _, newImage in
                if let image = newImage {
                    saveBeforeImage(image)
                }
            }
            .overlay(
                AchievementToastContainer()
            )
        }
    }
    
    // MARK: - Task Image Section
    private var taskImageSection: some View {
        VStack(spacing: 16) {
            // Before Image
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("BEFORE")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Before photo section")
                .accessibilityAddTraits(.isHeader)
                
                if let image = task.beforeImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(16)
                        .shadow(radius: 4)
                        .accessibilityLabel("Before photo of task")
                } else {
                    // No before image - show placeholder with option to add
                    VStack(spacing: 16) {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(task.taskCategory.color).opacity(0.2))
                            .frame(height: 160)
                            .overlay(
                                Image(systemName: task.taskCategory.icon)
                                    .font(.system(size: 60))
                                    .foregroundColor(Color(task.taskCategory.color))
                                    .accessibilityHidden(true)
                            )
                        
                        // Add before photo button
                        Button {
                            showingBeforeImageOptions = true
                        } label: {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Add Before Photo")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.accentColor)
                            .cornerRadius(20)
                        }
                        .accessibilityLabel("Add before photo")
                        .accessibilityHint("Take or choose a photo to document the task before starting")
                    }
                    .accessibilityLabel("No before photo available")
                }
            }
            
            // After Image (if completed)
            if task.taskStatus == .done {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("AFTER")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Color("doneColor"))
                        Spacer()
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("After photo section")
                    .accessibilityAddTraits(.isHeader)
                    
                    if let image = task.afterImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(16)
                            .shadow(radius: 4)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color("doneColor"), lineWidth: 3)
                                    .accessibilityHidden(true)
                            )
                            .accessibilityLabel("After photo showing completed task")
                    } else {
                        // No after image - show capture options
                        VStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color("doneColor").opacity(0.1))
                                .frame(height: 120)
                                .overlay(
                                    VStack(spacing: 8) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 40))
                                            .foregroundColor(Color("doneColor"))
                                        Text("Add After Photo")
                                            .font(.headline)
                                            .foregroundColor(Color("doneColor"))
                                    }
                                )
                            
                            // Camera button
                            Button {
                                showingImagePicker = true
                            } label: {
                                HStack {
                                    Image(systemName: "camera.fill")
                                    Text("Take Photo")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color("doneColor"))
                                .cornerRadius(12)
                            }
                            
                            // Photo Library button
                            Button {
                                showingPhotoLibrary = true
                            } label: {
                                HStack {
                                    Image(systemName: "photo.on.rectangle")
                                    Text("Choose from Library")
                                }
                                .font(.headline)
                                .foregroundColor(Color("doneColor"))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color("doneColor").opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Task Info Section
    private var taskInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            Text(task.title ?? "Untitled Task")
                .font(.title)
                .fontWeight(.bold)
                .accessibilityLabel("Task title: \(task.title ?? "Untitled Task")")
            
            // Category Badge
            HStack {
                Image(systemName: task.taskCategory.icon)
                    .accessibilityHidden(true)
                Text(task.taskCategory.displayName)
            }
            .font(.subheadline)
            .foregroundColor(Color(task.taskCategory.color))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(task.taskCategory.color).opacity(0.15))
            .cornerRadius(20)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Category: \(task.taskCategory.displayName)")
            
            // Description
            if let description = task.taskDescription, !description.isEmpty {
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel("Description: \(description)")
            }
            
            // Urgent Badge
            if task.isUrgent && task.taskStatus != .done {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(Color("urgencyHigh"))
                        .accessibilityHidden(true)
                    Text("Urgent")
                        .fontWeight(.semibold)
                }
                .foregroundColor(Color("urgencyHigh"))
                .padding()
                .background(Color("urgencyHigh").opacity(0.1))
                .cornerRadius(12)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Urgent task")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Action Buttons
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            if task.taskStatus == .todo {
                Button {
                    Haptics.shared.taskMoved()
                    taskViewModel.updateTaskStatus(task, to: .doing)
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: "play.circle.fill")
                            .accessibilityHidden(true)
                        Text("Start Task")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("doingColor"))
                    .cornerRadius(16)
                }
                .accessibilityLabel("Start Task")
                .accessibilityHint("Moves task from To Do to Doing status")
                
                Button {
                    Haptics.shared.cameraShutter()
                    showingCompletionOptions = true
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .accessibilityHidden(true)
                        Text("Complete Task")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("doneColor"))
                    .cornerRadius(16)
                }
                .accessibilityLabel("Complete Task")
                .accessibilityHint("Opens options to add after photo and mark task as completed")
            } else if task.taskStatus == .doing {
                // Focus Timer Button
                Button {
                    Haptics.shared.buttonTap()
                    showingFocusTimer = true
                } label: {
                    HStack {
                        Image(systemName: "timer.circle.fill")
                            .accessibilityHidden(true)
                        Text("Start Focus Timer")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .cornerRadius(16)
                }
                .accessibilityLabel("Start Focus Timer")
                .accessibilityHint("Opens focus timer to work on this task without distractions")
                
                Button {
                    Haptics.shared.cameraShutter()
                    showingCompletionOptions = true
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .accessibilityHidden(true)
                        Text("Complete Task")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("doneColor"))
                    .cornerRadius(16)
                }
                .accessibilityLabel("Complete Task")
                .accessibilityHint("Opens options to add after photo and mark task as completed")
                
                Button {
                    Haptics.shared.taskMoved()
                    taskViewModel.updateTaskStatus(task, to: .todo)
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: "arrow.uturn.backward.circle")
                            .accessibilityHidden(true)
                        Text("Move Back to To Do")
                    }
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                }
                .accessibilityLabel("Move Back to To Do")
                .accessibilityHint("Returns task from Doing back to To Do status")
            } else {
                // Task is done
                Button {
                    Haptics.shared.taskMoved()
                    taskViewModel.updateTaskStatus(task, to: .todo)
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise.circle")
                            .accessibilityHidden(true)
                        Text("Reopen Task")
                    }
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                }
                .accessibilityLabel("Reopen Task")
                .accessibilityHint("Moves completed task back to To Do status")
            }
        }
    }
    
    // MARK: - Metadata Section
    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Details")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            
            VStack(spacing: 12) {
                // Created Date
                HStack {
                    Image(systemName: "calendar.badge.plus")
                        .foregroundColor(.secondary)
                        .accessibilityHidden(true)
                    Text("Created")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(task.createdAt?.formattedString() ?? "Unknown")
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Created")
                .accessibilityValue(task.createdAt?.formattedString() ?? "Unknown")
                
                Divider()
                    .accessibilityHidden(true)
                
                // Due Date (if set)
                if let dueDate = task.dueDate {
                    HStack {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundColor(task.isOverdue ? Color("urgencyHigh") : .secondary)
                            .accessibilityHidden(true)
                        Text("Due")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(dueDate.formattedString())
                            .foregroundColor(task.isOverdue ? Color("urgencyHigh") : .primary)
                        
                        if task.isOverdue {
                            Text("Overdue")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color("urgencyHigh"))
                                .cornerRadius(8)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Due date")
                    .accessibilityValue(task.isOverdue ? "Overdue, due \(dueDate.formattedString())" : dueDate.formattedString())
                }
                
                // Completed Date (if done)
                if let completedAt = task.completedAt {
                    Divider()
                        .accessibilityHidden(true)
                    
                    HStack {
                        Image(systemName: "checkmark.circle")
                            .foregroundColor(Color("doneColor"))
                            .accessibilityHidden(true)
                        Text("Completed")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(completedAt.formattedString())
                            .foregroundColor(Color("doneColor"))
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Completed")
                    .accessibilityValue(completedAt.formattedString())
                }
                
                // Status
                Divider()
                    .accessibilityHidden(true)
                
                HStack {
                    Image(systemName: "flag.fill")
                        .foregroundColor(Color(task.taskStatus.color))
                        .accessibilityHidden(true)
                    Text("Status")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(task.taskStatus.displayName)
                        .fontWeight(.medium)
                        .foregroundColor(Color(task.taskStatus.color))
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Status")
                .accessibilityValue(task.taskStatus.displayName)
            }
            .font(.subheadline)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func completeTask() {
        Haptics.shared.taskCompleted()
        taskViewModel.completeTask(task, afterImage: afterImage)
        
        // Announce completion for VoiceOver
        let announcement = "Task completed! \(task.title ?? "Task") moved to Done."
        UIAccessibility.post(notification: .announcement, argument: announcement)
        
        dismiss()
        onComplete(task)
    }
    
    private func deleteTask() {
        Haptics.shared.error()
        taskViewModel.deleteTask(task)
        
        // Announce deletion for VoiceOver
        let announcement = "Task deleted."
        UIAccessibility.post(notification: .announcement, argument: announcement)
        
        dismiss()
    }
    
    private func saveBeforeImage(_ image: UIImage) {
        Haptics.shared.success()
        
        // Save the before image to the task
        task.beforeImagePath = ImageStorage.shared.saveImage(image)
        
        // Save the context
        do {
            try task.managedObjectContext?.save()
            
            // Announce for VoiceOver
            let announcement = "Before photo added to task."
            UIAccessibility.post(notification: .announcement, argument: announcement)
            
            // Reset the temporary image
            beforeImage = nil
        } catch {
            print("Error saving before image: \(error)")
            Haptics.shared.error()
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let task = TaskEntity(context: context)
    task.id = UUID()
    task.title = "Clean the Kitchen"
    task.taskDescription = "The dishes have piled up and need cleaning"
    task.taskCategory = .clean
    task.taskStatus = .todo
    task.createdAt = Date()
    task.isUrgent = true
    
    return TaskDetailView(
        task: task,
        taskViewModel: TaskViewModel(context: context),
        onComplete: { _ in }
    )
}
