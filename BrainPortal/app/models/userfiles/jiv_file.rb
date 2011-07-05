
#
# CBRAIN Project
#
#JivFile model
#
# Original author: Tarek Sherif
#
# $Id$
#

class JivFile < FileCollection

  Revision_info=CbrainFileRevision[__FILE__]
  
  has_viewer :partial  => "jiv_file", :if  => :is_locally_synced? 
  
  def format_name
    "JIV"
  end
  
  def self.file_name_pattern
    /\.jiv$/i
  end
  
  def base_name
    @base_name ||= self.name.sub(/\.jiv$/, "")
  end
  
  def header_path
    @header_path ||= self.list_files.map(&:name).find{ |file| file =~ /\.header$/  }
  end
  
  def raw_byte_path
    @raw_byte_path ||= self.list_files.map(&:name).find{ |file| file =~ /\.raw_byte/  }
  end
  
  def gzipped?
    @gzipped ||= self.raw_byte_path =~ /\.gz$/
  end

end
