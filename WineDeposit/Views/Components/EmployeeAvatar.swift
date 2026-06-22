import SwiftUI

struct EmployeeAvatar: View {
    let employee: Employee
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: employee.isManager
                            ? [.purple, .indigo]
                            : [.blue, .cyan],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(initials)
                .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("\(employee.name)的大頭貼")
    }

    private var initials: String {
        String(employee.name.prefix(2))
    }
}
