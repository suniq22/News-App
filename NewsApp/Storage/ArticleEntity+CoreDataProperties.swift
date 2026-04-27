public import Foundation
public import CoreData


public typealias ArticleEntityCoreDataPropertiesSet = NSSet

extension ArticleEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ArticleEntity> {
        return NSFetchRequest<ArticleEntity>(entityName: "ArticleEntity")
    }

    @NSManaged public var id: String?
    @NSManaged public var title: String?
    @NSManaged public var category: String?
    @NSManaged public var publishedAt: Date?
    @NSManaged public var sourceIconURL: String?
    @NSManaged public var articleURL: String?
    @NSManaged public var sourceName: String?
    @NSManaged public var status: Int16

}

extension ArticleEntity : Identifiable {

}
